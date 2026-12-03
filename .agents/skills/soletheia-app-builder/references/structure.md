# Structure

Use for Flutter module boundaries, public exports, file naming, Dart and Rust method names, provider definitions, and Dart application exceptions.

### DO put each Dart enum value on its own line and leave a blank line between Freezed variants

Apply this project style to hand-written Dart. End a simple enum's last value with a
trailing comma so the configured formatter keeps the vertical layout. In an enhanced
enum with members, end the value list with a semicolon. In a Freezed sealed class,
separate adjacent variant factories with one blank line. Keep a variant's documentation
and annotations with its factory.

**Good**

```dart
enum Phase {
  idle,
  active,
}

@freezed
sealed class Result with _$Result {
  const factory Result.ready() = Ready;

  const factory Result.failed(String reason) = Failed;
}
```

**Bad**

```dart
enum Phase { idle, active }

@freezed
sealed class Result with _$Result {
  const factory Result.ready() = Ready;
  const factory Result.failed(String reason) = Failed;
}
```

### DON'T declare extensions in hand-written Dart

This project uses the owning type's methods or a named function with an explicit
argument. Apply this convention to application code and test helpers. Generated
APIs such as typed routes can still be called normally.

**Bad**

```dart
extension StatusLabels on AppLocalizations {
  String labelFor(Status status) { /* ... */ }
}
```

**Good**

```dart
String labelFor(AppLocalizations l10n, Status status) { /* ... */ }
```

### PREFER short verbs when the receiver identifies the object

For Dart and Rust services, stores, and repositories, read the method name with its
receiver. Use verbs such as `generate`, `parse`, `derive`, `create`, `save`, `select`,
and `delete` when the type already identifies the object. Keep qualifiers that
distinguish operations or results, such as `watchAll` and `watchMany`.
For standalone Rust bridge functions, include the object so the name also reads
clearly when imported directly.

**Good**

```rust
mnemonic_parser.parse(phrase)
mnemonic_store.save(&mnemonic)
derive_mnemonic_wallet_account_keys(id, passphrase, existing_address, existing_path, new_path)
```

```dart
final accounts = walletAccountRepository.watchAll();
final mints = mintAccountReader.watchMany(addresses);
```

**Bad**

```rust
mnemonic_parser.parse_mnemonic(phrase)
mnemonic_store.save_mnemonic(&mnemonic)
create(wordlist, source, passphrase, derivation_path)
```

```dart
final accounts = walletAccountRepository.watchAllAccounts();
final mints = mintAccountReader.watch(addresses); // Hides the batch operation.
```

### DO use adjacent, same-name barrel files

Expose a module through its adjacent barrel, including feature submodules. Name a view module
after its screen's role. Use singular domain names unless the established term is naturally plural.

**Good**

```text
view.dart → view/item_list.dart → view/item_list/item_list_view.dart
```

**Bad**

```text
view/items/index.dart → view/items/item_view.dart (ambiguous list/detail role)
```

### DO give independent definitions their own matching files

Use one file per independently named type, service or provider. Keep a sealed family and its
variants together. Put screen-specific tiles, fields and controls beside their owning View.
Move a widget to a shared module when callers actually share it.

**Good**

```text
data/record_reader.dart           provider that supplies a reader
data/records.dart                 provider that watches its results
view/item_list/item_list_tile.dart
```

**Bad**

```text
data/data.dart defines both providers and a reader exception.
view/widgets.dart collects unrelated components from several screens.
```

### DO mirror application domains under each infrastructure technology

In Dart and Rust, including CLI tools, organize an adapter under its technology and the
application domain that owns its contract. Keep CLI argument handling in the entry package.
The package or crate boundary can differ between products while this module convention stays the same.

**Good**

```text
application/<domain>/<contract>
infrastructure/<technology>/<domain>/<implementation>
```

**Bad**

```text
infrastructure/<technology>/ contains readers, writers and parsers from unrelated domains.
```

### DO define Riverpod providers with code generation

Name the source file and annotated function for the concept. The generator supplies the Provider
suffix. Keep lifecycle ownership explicit when a provider creates a disposable object.

**Good**

```dart
// routing/router.dart (excerpt)
part 'router.g.dart';

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(routes: $appRoutes);
  ref.onDispose(router.dispose);
  return router;
}
// Consumer: ref.watch(routerProvider)
```

**Bad**

```dart
// A second, manually maintained provider for the same generated router.
final routerProvider = Provider((ref) => GoRouter(routes: $appRoutes));
```

### DO use block bodies for multiline Dart functions

In hand-written Dart, reserve `=>` for functions that fit on one line after formatting.
Use a block for multiline methods, factories, getters, and callbacks. Return the value
explicitly when the function produces one.

**Good**

```dart
bool isAtLeast(Bp other) => minWidth >= other.minWidth;

Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: Text(title)),
    body: content,
  );
}
```

**Bad**

```dart
Widget build(BuildContext context) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: content,
);
```

### DO give each service its own error contract

Use a service-specific Error in Rust and Exception in Dart. Even when two
services report identical failures, each service owns its variants and can
evolve them independently. Place the failure type beside its service interface
in a dedicated file. Keep the public contract in the application module and
translate backend failures inside the infrastructure adapter.

**Good**

```rust
fn export(&self, id: MnemonicId) -> Result<Mnemonic, MnemonicExporterError>;
```

```dart
// mnemonic/mnemonic_exporter.dart
abstract interface class MnemonicExporter {
  /// Exports the words in their original order.
  Future<Mnemonic> export(MnemonicId id);
}
```

**Bad**

```rust
fn export(&self, id: MnemonicId) -> Result<Mnemonic, SecretExportError>;
```

```dart
// A shared exception makes callers depend on every kind of secret export.
throw SecretExportException('Authentication canceled');
```

### DO preserve the information a caller needs to recover

Expose failures that require different actions as distinct types or variants.
When a caller can retry part of an operation, carry the completed result it
needs for that retry. Preserve a useful cause as a typed value. Keep the
backend-specific conversion next to the adapter that understands it, and
choose localized messages in the UI.

**Good**

```dart
// Keys were imported successfully. The caller can retry saving this account.
throw MnemonicWalletAccountImporterException(account, error);
```

**Bad**

```dart
throw Exception('Import failed: ${error.toString()}');
```

### DO model expected application failures as sealed exception families

Group related failures under a feature-specific sealed class that implements `Exception`.
Define each failure as a final subclass and keep the family together in the same
`*_exception.dart` file. Callers can catch the base type and use an exhaustive switch
when each variant needs different handling. Give variants only the data needed for
recovery or display, such as a byte count. Keep entropy, seed words, and private keys
out of exception fields and messages.

**Good**

```dart
// mnemonic_entropy_exception.dart
sealed class MnemonicEntropyException implements Exception {
  const MnemonicEntropyException();
}

final class InvalidEntropyLengthException extends MnemonicEntropyException {
  const InvalidEntropyLengthException(this.actualBytes);

  final int actualBytes;
}

// At the validation site: throw InvalidEntropyLengthException(bytes.length);
```

**Bad**

```dart
// Callers must interpret the message to identify this input failure.
throw ArgumentError('Invalid entropy length.');
```

### DO name the exception type when handling failures

Use an `on` clause in hand-written Dart. Catch the specific recoverable exception when the
interface exposes one. At a UI operation boundary that offers the same recovery for all
operational exceptions, use `on Exception` so programming errors still surface.

**Good**

```dart
try {
  await save();
} on Exception {
  showSaveFailure();
}
```

**Bad**

```dart
try {
  await save();
} catch (_) {
  showSaveFailure();
}
```
