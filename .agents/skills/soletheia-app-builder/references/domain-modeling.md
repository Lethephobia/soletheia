# Domain modeling

Use when translating protocol data into public application types in Dart or Rust.

### DO preserve the protocol's field names and meanings

Check the upstream schema for the specific account, response or document being decoded.
Apply language casing conventions, such as Dart lowerCamelCase. Put extra type information
in the value object's name. When a wallet concept combines several protocols or represents a
calculated value, give it a name that describes that concept.

**Good**

```dart
TokenImageUri? image; // Wire field: image
AccountAddress? updateAuthority; // Wire field: update_authority
```

**Bad**

```dart
TokenImageUri? logoUri; // Renames image and narrows its meaning.
AccountAddress? address; // Loses the authority's role.
```

### DO type the defined fields and preserve explicitly open-ended data

Give documented fields their own properties and model optionality from the schema. Use
value objects for identity, units, formats or invariants that callers need to distinguish.
Keep a parsed URI as a `Uri` inside its VO. If the format allows arbitrary key/value pairs,
preserve those entries in an immutable map VO with the format's value type. Use sealed
variants when different formats define different fields.

**Good**

```dart
// Excerpt from a field list. The extension map preserves publisher-defined keys.
TokenName name;
TokenMetadataUri? uri;
TokenAdditionalMetadata additionalMetadata;
```

**Bad**

```dart
Map<String, Object?> fields; // Every caller must rediscover the schema.
```
