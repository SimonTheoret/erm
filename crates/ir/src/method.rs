use http::Method;
use serde::{Deserialize, Serialize};
use thiserror::Error;

#[derive(Debug, Clone, Deserialize, Serialize, PartialEq, Eq, PartialOrd, Ord)]
pub enum MethodIR {
    Options,
    Get,
    Post,
    Put,
    Delete,
    Head,
    Trace,
    Connect,
    Patch,
    Query,
    Extension(ExtensionMethodIR),
}

#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
#[serde(try_from = "String", into = "String")]
pub struct ExtensionMethodIR(String);

#[derive(Debug, Error, PartialEq, Eq)]
pub enum InvalidExtensionMethod {
    #[error("{0:?} is not a valid HTTP method token")]
    NotAToken(String),
    #[error(
        "{0:?} is not an extension method: OPTIONS, GET, POST, PUT, DELETE, HEAD, TRACE, CONNECT, PATCH and QUERY have their own variants"
    )]
    NamedMethod(String),
}

impl TryFrom<String> for ExtensionMethodIR {
    type Error = InvalidExtensionMethod;

    fn try_from(token: String) -> Result<Self, Self::Error> {
        match Method::from_bytes(token.as_bytes()).map(MethodIR::from) {
            Ok(MethodIR::Extension(method)) => Ok(method),
            Ok(_) => Err(InvalidExtensionMethod::NamedMethod(token)),
            Err(_) => Err(InvalidExtensionMethod::NotAToken(token)),
        }
    }
}

impl From<ExtensionMethodIR> for String {
    fn from(method: ExtensionMethodIR) -> Self {
        method.0
    }
}

impl From<Method> for MethodIR {
    fn from(value: Method) -> Self {
        if value == Method::GET {
            Self::Get
        } else if value == Method::OPTIONS {
            Self::Options
        } else if value == Method::POST {
            Self::Post
        } else if value == Method::PUT {
            Self::Put
        } else if value == Method::DELETE {
            Self::Delete
        } else if value == Method::HEAD {
            Self::Head
        } else if value == Method::TRACE {
            Self::Trace
        } else if value == Method::CONNECT {
            Self::Connect
        } else if value == Method::PATCH {
            Self::Patch
        } else if value == Method::QUERY {
            Self::Query
        } else {
            Self::Extension(ExtensionMethodIR(value.as_str().to_owned()))
        }
    }
}

impl From<MethodIR> for Method {
    fn from(value: MethodIR) -> Self {
        match value {
            MethodIR::Options => Method::OPTIONS,
            MethodIR::Get => Method::GET,
            MethodIR::Post => Method::POST,
            MethodIR::Put => Method::PUT,
            MethodIR::Delete => Method::DELETE,
            MethodIR::Head => Method::HEAD,
            MethodIR::Trace => Method::TRACE,
            MethodIR::Connect => Method::CONNECT,
            MethodIR::Patch => Method::PATCH,
            MethodIR::Query => Method::QUERY,
            MethodIR::Extension(ExtensionMethodIR(token)) => Method::from_bytes(token.as_bytes())
                .expect("ExtensionMethodIR holds a token that Method::from_bytes accepted"),
        }
    }
}

#[cfg(test)]
mod tests {
    use http::Method;
    use test_case::test_case;

    use super::{ExtensionMethodIR, InvalidExtensionMethod, MethodIR};
    use crate::Exchange;

    fn assert_round_trips(token: &str) {
        let method = Method::from_bytes(token.as_bytes()).unwrap();
        let stored = ron::to_string(&MethodIR::from(method.clone())).unwrap();
        let back = Method::from(ron::from_str::<MethodIR>(&stored).unwrap());
        assert_eq!(back, method);
    }

    #[test_case("OPTIONS")]
    #[test_case("GET")]
    #[test_case("POST")]
    #[test_case("PUT")]
    #[test_case("DELETE")]
    #[test_case("HEAD")]
    #[test_case("TRACE")]
    #[test_case("CONNECT")]
    #[test_case("PATCH")]
    #[test_case("QUERY")]
    fn standard_methods_round_trip_through_ron(token: &str) {
        assert_round_trips(token);
    }

    #[test_case("PROPFIND")]
    #[test_case("MKCOL")]
    #[test_case("PURGE")]
    #[test_case("get"; "lowercase get")]
    fn extension_methods_round_trip_through_ron(token: &str) {
        assert_round_trips(token);
    }

    #[test]
    fn deserialization_accepts_a_valid_method_token() {
        let parsed: MethodIR = ron::from_str(r#"Extension("PROPFIND")"#).unwrap();

        assert_eq!(Method::from(parsed).as_str(), "PROPFIND");
    }

    #[test_case(r#"Extension("")"#; "empty token")]
    #[test_case(r#"Extension("PROP FIND")"#; "token with a space")]
    #[test_case(r#"Extension("GET")"#; "get spelled as an extension")]
    #[test_case(r#"Extension("QUERY")"#; "query spelled as an extension")]
    fn deserialization_rejects_invalid_extensions(stored: &str) {
        assert!(ron::from_str::<MethodIR>(stored).is_err());
    }

    #[test_case("PROP FIND", InvalidExtensionMethod::NotAToken; "not a token")]
    #[test_case("GET", InvalidExtensionMethod::NamedMethod; "named method")]
    fn extension_conversion_names_the_broken_rule(
        token: &str,
        reason: fn(String) -> InvalidExtensionMethod,
    ) {
        assert_eq!(
            ExtensionMethodIR::try_from(token.to_owned()),
            Err(reason(token.to_owned()))
        );
    }

    #[test]
    fn mock_recorded_with_a_unit_method_variant_still_parses() {
        let mock = r#"(
            request: (
                parts: (
                    method: Get,
                    version: Http11,
                    headers: ({}),
                    uri: "/x",
                ),
                body: Text(""),
                delay: (secs: 0, nanos: 0),
            ),
            response: (
                parts: (
                    url: ("http://127.0.0.1:5620/x"),
                    version: Http11,
                    headers: ({}),
                    status: (200),
                ),
                body: [],
            ),
            id: (Text("id-get")),
        )"#;

        let exchange: Exchange = ron::from_str(mock).unwrap();

        assert_eq!(Method::from(exchange.request.parts.method), Method::GET);
    }
}
