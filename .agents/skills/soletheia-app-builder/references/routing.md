# Routing

Use when choosing the owning navigator, startup redirects or branch behavior for typed routes.

### DO let the parent define each typed route's path and navigator

Keep route declarations grouped by their owning navigator. Use relative route data for destinations
shared by multiple parents. Place a destination on the root navigator when it should cover the
shell. Register the generated `$appRoutes` once and regenerate bindings after declaration changes.

**Good**

```text
Both parent annotations reference the same typed relative child declaration.
```

**Bad**

```text
A shared destination hard-codes a URL that assumes one particular parent.
```

### DO choose the initial location from resolved application state

When startup navigation depends on persisted data, expose readiness through the app's
ViewModel and keep the router mounted during later retries. Choose destinations from
resolved state. A redirect that needs an existing screen query can read its ViewModel
without opening another repository subscription. Reevaluate after the writes that determine
the destination have succeeded.

**Good**

```text
Read persisted state -> choose initial typed destination.
```

**Bad**

```text
Treat loading as empty and briefly show the wrong flow.
```

### DO let the shell own branch navigation

Read the active branch from `StatefulNavigationShell.currentIndex` and switch with `goBranch`.
Keep the same navigation shell mounted across breakpoints to preserve branch stacks. The shell
can build its responsive UI directly. Extract a layout when another shell needs the same presentation.

**Good**

```text
The navigation bar and rail both select the active branch and call goBranch on the same navigator.
```

**Bad**

```text
The shell inspects the child widget’s runtime type to infer the active branch.
```
