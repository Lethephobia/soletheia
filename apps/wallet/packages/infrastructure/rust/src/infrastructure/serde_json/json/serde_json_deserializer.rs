use crate::application::json::{JsonDeserializer, JsonDeserializerError, JsonValue};
use serde_json::Value;

pub struct SerdeJsonDeserializer;

impl JsonDeserializer for SerdeJsonDeserializer {
    fn deserialize(&self, source: &[u8]) -> Result<JsonValue, JsonDeserializerError> {
        serde_json::from_slice::<Value>(source)
            .map_err(|_| JsonDeserializerError::InvalidJson)?
            .try_into()
    }
}

impl TryFrom<Value> for JsonValue {
    type Error = JsonDeserializerError;

    fn try_from(value: Value) -> Result<Self, Self::Error> {
        Ok(match value {
            Value::Null => Self::Null,
            Value::Bool(value) => Self::Boolean(value),
            Value::Number(number) => {
                if let Some(value) = number.as_i64() {
                    Self::Integer(value)
                } else if let Some(value) = number.as_u64() {
                    Self::Unsigned(value)
                } else {
                    Self::Decimal(number.as_f64().ok_or(JsonDeserializerError::InvalidJson)?)
                }
            }
            Value::String(value) => Self::Text(value),
            Value::Array(items) => Self::Array(
                items
                    .into_iter()
                    .map(Self::try_from)
                    .collect::<Result<_, _>>()?,
            ),
            Value::Object(fields) => Self::Object(
                fields
                    .into_iter()
                    .map(|(key, value)| Ok((key, Self::try_from(value)?)))
                    .collect::<Result<_, Self::Error>>()?,
            ),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn preserves_nested_numbers() -> Result<(), JsonDeserializerError> {
        let value = SerdeJsonDeserializer.deserialize(br#"{"values":[-9223372036854775808,9223372036854775807,9223372036854775808,18446744073709551615,1.25]}"#)?;
        assert_eq!(
            value,
            JsonValue::Object(
                [(
                    "values".into(),
                    JsonValue::Array(vec![
                        JsonValue::Integer(i64::MIN),
                        JsonValue::Integer(i64::MAX),
                        JsonValue::Unsigned(1 << 63),
                        JsonValue::Unsigned(u64::MAX),
                        JsonValue::Decimal(1.25),
                    ])
                )]
                .into()
            )
        );
        Ok(())
    }

    #[test]
    fn rejects_malformed_input() {
        for input in [b"{".as_slice(), b"[] true", b"\"\xff\""] {
            assert!(matches!(
                SerdeJsonDeserializer.deserialize(input),
                Err(JsonDeserializerError::InvalidJson)
            ));
        }
    }
}
