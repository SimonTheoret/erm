use std::fmt::Display;

use serde::{Deserialize, Serialize};
use thiserror::Error;

use super::TextOrBytes;

const MAX_LEN: usize = 200;

const RESERVED_NAMES: [&str; 24] = [
    "con", "prn", "aux", "nul", "com0", "com1", "com2", "com3", "com4", "com5", "com6", "com7",
    "com8", "com9", "lpt0", "lpt1", "lpt2", "lpt3", "lpt4", "lpt5", "lpt6", "lpt7", "lpt8", "lpt9",
];

#[derive(Debug, Serialize, Deserialize, PartialEq, Eq, PartialOrd, Ord, Clone, Hash)]
#[serde(try_from = "RawId", into = "RawId")]
pub struct Id(String);

#[derive(Debug, Error, PartialEq, Eq)]
pub enum InvalidId {
    #[error("invalid x-erm-id: the id is empty")]
    Empty,
    #[error(
        "invalid x-erm-id: {character:?} at index {index} is not a lowercase ASCII letter, a digit, '-', or '_'"
    )]
    ForbiddenCharacter { index: usize, character: char },
    #[error("invalid x-erm-id: byte {byte:#04x} at index {index} is not valid UTF-8")]
    NotUtf8 { index: usize, byte: u8 },
    #[error("invalid x-erm-id: the id has {length} characters, more than the {max} allowed", max = MAX_LEN)]
    TooLong { length: usize },
    #[error(
        "invalid x-erm-id: '{0}' is a name Windows reserves (con, prn, aux, nul, com0 to com9, lpt0 to lpt9)"
    )]
    ReservedName(String),
}

impl Id {
    pub fn parse(value: &[u8]) -> Result<Self, InvalidId> {
        let id = std::str::from_utf8(value).map_err(|err| {
            let index = err.valid_up_to();
            InvalidId::NotUtf8 {
                index,
                byte: value[index],
            }
        })?;
        if id.is_empty() {
            return Err(InvalidId::Empty);
        }
        let allowed = |c: char| matches!(c, 'a'..='z' | '0'..='9' | '-' | '_');
        if let Some((index, character)) = id.char_indices().find(|&(_, c)| !allowed(c)) {
            return Err(InvalidId::ForbiddenCharacter { index, character });
        }
        if id.len() > MAX_LEN {
            return Err(InvalidId::TooLong { length: id.len() });
        }
        if RESERVED_NAMES.contains(&id) {
            return Err(InvalidId::ReservedName(id.to_owned()));
        }
        Ok(Self(id.to_owned()))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

#[derive(Serialize, Deserialize)]
#[serde(rename = "Id")]
struct RawId(TextOrBytes);

impl TryFrom<RawId> for Id {
    type Error = InvalidId;
    fn try_from(raw: RawId) -> Result<Self, InvalidId> {
        Self::parse(raw.0.as_ref())
    }
}

impl From<Id> for RawId {
    fn from(id: Id) -> Self {
        Self(id.0.into())
    }
}

impl Display for Id {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{:#?}", self.0)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use test_case::test_case;

    fn forbidden(index: usize, character: char) -> InvalidId {
        InvalidId::ForbiddenCharacter { index, character }
    }

    fn reserved(name: &str) -> InvalidId {
        InvalidId::ReservedName(name.into())
    }

    #[test_case("a"; "shortest")]
    #[test_case("az09-_"; "every kind of allowed character")]
    #[test_case(&"a".repeat(200); "longest")]
    #[test_case("com"; "com without a digit")]
    #[test_case("com10"; "com with two digits")]
    #[test_case("lpt"; "lpt without a digit")]
    #[test_case("conn"; "reserved name as a prefix")]
    fn parse_accepts_ids_inside_the_rule(id: &str) {
        assert_eq!(Id::parse(id.as_bytes()).unwrap().as_str(), id);
    }

    #[test_case(b"", InvalidId::Empty; "empty")]
    #[test_case("a".repeat(201).as_bytes(), InvalidId::TooLong { length: 201 }; "too long")]
    #[test_case(b"Foo", forbidden(0, 'F'); "leading uppercase")]
    #[test_case(b"fooZ", forbidden(3, 'Z'); "trailing uppercase")]
    #[test_case(b"a/b", forbidden(1, '/'); "slash")]
    #[test_case(b"a.b", forbidden(1, '.'); "dot")]
    #[test_case(b"a b", forbidden(1, ' '); "space")]
    #[test_case(b"a`", forbidden(1, '`'); "backtick")]
    #[test_case(b"z{", forbidden(1, '{'); "brace")]
    #[test_case(b"9:", forbidden(1, ':'); "colon")]
    #[test_case("é".as_bytes(), forbidden(0, 'é'); "non ascii")]
    #[test_case(b"con", reserved("con"); "reserved con")]
    #[test_case(b"prn", reserved("prn"); "reserved prn")]
    #[test_case(b"aux", reserved("aux"); "reserved aux")]
    #[test_case(b"nul", reserved("nul"); "reserved nul")]
    #[test_case(b"com0", reserved("com0"); "reserved com0")]
    #[test_case(b"com9", reserved("com9"); "reserved com9")]
    #[test_case(b"lpt0", reserved("lpt0"); "reserved lpt0")]
    #[test_case(b"lpt9", reserved("lpt9"); "reserved lpt9")]
    #[test_case(b"ok\xff", InvalidId::NotUtf8 { index: 2, byte: 0xff }; "not utf8")]
    fn parse_names_the_rule_each_id_breaks(id: &[u8], reason: InvalidId) {
        assert_eq!(Id::parse(id), Err(reason));
    }

    #[test]
    fn parse_reports_a_forbidden_character_before_the_length() {
        let id = format!("{}A", "a".repeat(200));
        assert_eq!(
            Id::parse(id.as_bytes()),
            Err(InvalidId::ForbiddenCharacter {
                index: 200,
                character: 'A'
            })
        );
    }

    #[test]
    fn keeps_the_recorded_ron_format() {
        let id = Id::parse(b"login").unwrap();
        assert_eq!(ron::to_string(&id).unwrap(), r#"(Text("login"))"#);
        assert_eq!(ron::from_str::<Id>(r#"(Text("login"))"#).unwrap(), id);
    }
}
