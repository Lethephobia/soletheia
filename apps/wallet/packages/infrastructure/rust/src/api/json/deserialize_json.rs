use crate::{
    application::json::{JsonDeserializer, JsonDeserializerError, JsonValue},
    infrastructure::serde_json::json::SerdeJsonDeserializer,
};

pub fn deserialize_json(source: Vec<u8>) -> Result<JsonValue, JsonDeserializerError> {
    SerdeJsonDeserializer.deserialize(&source)
}
