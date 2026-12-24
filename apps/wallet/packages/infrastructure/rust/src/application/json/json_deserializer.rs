use super::{JsonDeserializerError, JsonValue};

pub trait JsonDeserializer {
    fn deserialize(&self, source: &[u8]) -> Result<JsonValue, JsonDeserializerError>;
}
