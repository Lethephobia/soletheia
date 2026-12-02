# Rust

Use for Rust service errors and the wallet's Flutter boundary. For Rust module layout across the
wallet and CLI tools, see [infrastructure modules](structure.md#do-mirror-application-domains-under-each-infrastructure-technology).
For trait methods and standalone bridge functions, see [method naming](structure.md#prefer-short-verbs-when-the-receiver-identifies-the-object).
For service error ownership across Rust and Dart, see [service error contracts](structure.md#do-give-each-service-its-own-error-contract).

### DO keep a service error next to its trait and propagate failures explicitly

Put the error enum in its own file in the service module. Translate library-specific errors
in the adapter that owns the dependency. Use `?` for recoverable failures. When the cause matters to the
caller, preserve the typed cause with `#[from]` or `#[source]`.
Separate attributed variants with a blank line so each message and its payload
can be read together.

**Good**

```rust
#[derive(Debug, thiserror::Error)]
pub enum MnemonicWalletAccountKeyDeriverError {
    #[error("could not load mnemonic: {0}")]
    MnemonicLoad(#[from] MnemonicStoreLoadError),

    #[error("the derived address does not match the existing account")]
    AddressMismatch,
}
```

**Bad**

```rust
let mnemonic = self.mnemonic_store.load(id).expect("could not load mnemonic");
```

### DO keep Rust behind the infrastructure package and a focused bridge facade

Keep Flutter-facing operations in the bridge API module. Reuse application types that the
bridge can expose directly. Convert to a bridge representation at the boundary when required.
Use a file named after its module and place child modules in the matching directory.

**Good**

```text
src/api/<domain>.rs exposes a use case through its application types.
src/<domain>.rs declares children in src/<domain>/.
```

**Bad**

```text
Copy a domain enum into the bridge even though its original type is supported.
src/<domain>/mod.rs defines a module with the directory name already available.
```

### DO preserve generated integration and the Native Assets build path

Inspect flutter_rust_bridge.yaml, hook/build.dart, Cargo manifests, and the toolchain before changing
the boundary. Native Assets hooks build Rust. Keep handwritten adapters and initialization in
`lib/src/rust/` and generated bindings in `lib/src/rust_bridge/`. Regenerate bridge bindings
with the project's compatible generator after API changes.
Inspect the generation diff; do not hand-edit frb_generated files. Treat toolchain versions and
platform support as live configuration, not immutable rules in this skill.

**Good**

```text
Change Rust API -> regenerate FRB bindings -> verify Dart and Rust consumers.
Change loader behavior -> edit the handwritten adapter and exercise initialization.
```

**Bad**

```text
Patch generated bindings to hide an API mismatch.
```
