use std::{
    fmt::Display,
    mem::take,
    pin::Pin,
    task::{Context, Poll},
    time::Instant,
};

use bytes::Bytes;
use futures::Stream;
use thiserror::Error;

use ir::{TextOrBytes, TimedFrame};

/// How far a proxied body was read before it was dropped.
/// `Unread` is normal: servers skip the body of HEAD, 1xx, 204 and 304 responses.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum BodyEnd {
    Unread,
    /// Dropped before its end, e.g. because the client went away.
    Partial,
    /// The upstream body failed.
    Failed,
    Complete,
}

impl BodyEnd {
    pub fn is_abrupt(self) -> bool {
        matches!(self, Self::Partial | Self::Failed)
    }
}

type OnEndFn = Box<dyn FnOnce(Vec<TimedFrame>, BodyEnd) + Send>;

/// Forwards an upstream body and records its frames.
/// Hands the frames to `on_end` once dropped, whether or not the body was polled to its end.
pub struct BodyStreamWithAcc<S> {
    stream: Pin<Box<S>>,
    frames: Vec<TimedFrame>,
    /// When the previous frame, or else the headers, arrived.
    previous_frame_at: Instant,
    end: BodyEnd,
    on_end_fn: Option<OnEndFn>,
}

impl<S> BodyStreamWithAcc<S> {
    pub fn new(
        stream: S,
        headers_received: Instant,
        on_end_fn: impl FnOnce(Vec<TimedFrame>, BodyEnd) + Send + 'static,
    ) -> Self {
        Self {
            stream: Box::pin(stream),
            frames: Vec::new(),
            previous_frame_at: headers_received,
            end: BodyEnd::Unread,
            on_end_fn: Some(Box::new(on_end_fn)),
        }
    }
}

impl<S> Drop for BodyStreamWithAcc<S> {
    fn drop(&mut self) {
        if let Some(on_end) = self.on_end_fn.take() {
            on_end(take(&mut self.frames), self.end);
        }
    }
}

#[derive(Debug, Error)]
pub enum StreamingResponseError {
    #[error("error when streaming the response: {0}")]
    StreamError(String),
}

impl<S, E> Stream for BodyStreamWithAcc<S>
where
    S: Stream<Item = Result<Bytes, E>>,
    E: Display,
{
    type Item = Result<Bytes, StreamingResponseError>;

    fn poll_next(self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<Option<Self::Item>> {
        let this = self.get_mut();
        let poll = this.stream.as_mut().poll_next(cx);
        this.end = match (&poll, this.end) {
            (_, BodyEnd::Failed) | (Poll::Ready(Some(Err(_))), _) => BodyEnd::Failed,
            (Poll::Ready(None), _) => BodyEnd::Complete,
            _ => BodyEnd::Partial,
        };
        match poll {
            Poll::Ready(Some(frame)) => match frame {
                Err(e) => Poll::Ready(Some(Err(StreamingResponseError::StreamError(
                    e.to_string(),
                )))),
                Ok(b) => {
                    let now = Instant::now();
                    let tf = TimedFrame {
                        content: TextOrBytes::from(b.clone()),
                        tslf: now - this.previous_frame_at,
                    };
                    this.frames.push(tf);
                    this.previous_frame_at = now;
                    Poll::Ready(Some(Ok(b)))
                }
            },
            Poll::Ready(None) => Poll::Ready(None),
            Poll::Pending => Poll::Pending,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use futures::{
        FutureExt, StreamExt,
        stream::{self, BoxStream},
    };
    use std::{io, sync::mpsc};
    use test_case::test_case;

    type Item = Result<Bytes, io::Error>;
    type Upstream = BoxStream<'static, Item>;

    fn frame(text: &'static str) -> Item {
        Ok(Bytes::from_static(text.as_bytes()))
    }

    fn upstream(items: Vec<Item>) -> Upstream {
        stream::iter(items).boxed()
    }

    fn a_then_b() -> Upstream {
        upstream(vec![frame("a"), frame("b")])
    }

    fn a_then_failure() -> Upstream {
        upstream(vec![frame("a"), Err(io::Error::other("upstream died"))])
    }

    /// Polls the body `polls` times, drops it, and returns what `on_end` received.
    fn drop_after(upstream: Upstream, polls: usize) -> (Vec<Vec<u8>>, BodyEnd) {
        let (tx, rx) = mpsc::channel();
        let mut body = BodyStreamWithAcc::new(upstream, Instant::now(), move |frames, end| {
            tx.send((frames, end)).unwrap()
        });
        for _ in 0..polls {
            body.next().now_or_never();
        }
        drop(body);
        let (frames, end) = rx.try_recv().expect("on_end runs on drop");
        let contents = frames.iter().map(|f| f.content.as_ref().to_vec()).collect();
        (contents, end)
    }

    #[test_case(a_then_b(), 0, &[], BodyEnd::Unread; "never polled")]
    #[test_case(stream::pending().boxed(), 1, &[], BodyEnd::Partial; "waiting on upstream")]
    #[test_case(upstream(vec![]), 1, &[], BodyEnd::Complete; "empty")]
    #[test_case(a_then_b(), 3, &["a", "b"], BodyEnd::Complete; "read to the end")]
    #[test_case(a_then_b(), 1, &["a"], BodyEnd::Partial; "dropped midway")]
    #[test_case(a_then_failure(), 2, &["a"], BodyEnd::Failed; "failed")]
    #[test_case(a_then_failure(), 3, &["a"], BodyEnd::Failed; "failed then polled")]
    fn dropping_the_body_reports_how_far_it_was_read(
        upstream: Upstream,
        polls: usize,
        frames: &[&str],
        end: BodyEnd,
    ) {
        let expected: Vec<Vec<u8>> = frames.iter().map(|f| f.as_bytes().to_vec()).collect();
        assert_eq!(drop_after(upstream, polls), (expected, end));
    }

    #[test_case(BodyEnd::Unread, false; "unread is not an abrupt end")]
    #[test_case(BodyEnd::Partial, true; "partial is an abrupt end")]
    #[test_case(BodyEnd::Failed, true; "failed is an abrupt end")]
    #[test_case(BodyEnd::Complete, false; "complete is not an abrupt end")]
    fn only_partial_and_failed_bodies_are_abrupt(end: BodyEnd, abrupt: bool) {
        assert_eq!(end.is_abrupt(), abrupt);
    }
}
