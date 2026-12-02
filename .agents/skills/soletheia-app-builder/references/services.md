# Services

Use when defining Dart or Rust application contracts, composing operations, or adding a data source.

### DO separate the application operation from its technology adapters

Define the interface or trait and its domain types in application. A use case that coordinates
several contracts also belongs there. Use `Default…` for its technology-independent implementation.
Name infrastructure implementations for the technology they use, such as `JsonRpc…`, `Sqlite…`
or `Rust…`. Inject the client or store through the constructor. Configure a shared client where
dependencies are assembled so that consumers can reuse connections and tests can supply a substitute.

**Good**

```text
ViewModel → application use case → injected key service and repository
RPC adapter → injected client configured for the selected endpoint
```

**Bad**

```text
The ViewModel coordinates native key operations and database writes.
Each reader constructs another client for the same endpoint.
```

### DO pass the unit of work explicitly to participating repository operations

Let the use case choose which writes must commit together. Inject the unit-of-work factory
and pass the same unit of work as the first argument to each participating repository method.
When an operation also affects an external store, handle partial success according to that
store's recovery contract. A database rollback covers writes made in its own transaction.

**Good**

```dart
await unitOfWorkFactory.run((uow) => repository.save(uow, record));
```

**Bad**

```text
Two repository methods independently open transactions for writes that must commit together.
```

### DO place filtering and aggregation with the consumer that defines them

A shared reader returns the records described by its query. Express selection and cardinality
in methods such as `watchByOwner`, `watchMany` and `watchAll`. Keep classification for a
particular use case in the service composing those readers. Batch lookups when the source
supports them. Apply display fallbacks per missing field so one absent value cannot replace
another value already available.

**Good**

```text
Two consumers reuse an owner query. Each applies its own classification.
A batch resolver fills missing images while preserving known names and symbols.
```

**Bad**

```text
A shared reader excludes a category because one list hides it.
One missing image causes every field in the record to be replaced.
```

### DO refresh a subscription when its inputs change and surface recovery

Key subscriptions by the inputs that affect their results. Share reads across consumers
that need the same data, including tabs. Recompute an enrichment when its lookup inputs
change. Distinguish a refresh within the same query from a change of owner or source.
If consumers observed an error, deliver the first subsequent success even when its payload
equals the previous successful value.

**Good**

```text
A quantity changes for an existing asset → update the quantity, reuse resolved display data.
Value A → error → value A → the consumer leaves its error state.
```

**Bad**

```text
Returning to a tab fetches identical metadata with no change to the lookup inputs.
Deduplication suppresses the success after an error and the error stays visible.
```
