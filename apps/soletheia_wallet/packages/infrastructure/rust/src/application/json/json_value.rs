use std::collections::HashMap;

/// Keep unsigned balances intact across the bridge, including values above i64::MAX.
#[derive(Clone, Debug, PartialEq)]
#[flutter_rust_bridge::frb(non_opaque)]
pub enum JsonValue {
    Null,
    Boolean(bool),
    Integer(i64),
    Unsigned(u64),
    Decimal(f64),
    Text(String),
    Array(Vec<JsonValue>),
    Object(HashMap<String, JsonValue>),
}
