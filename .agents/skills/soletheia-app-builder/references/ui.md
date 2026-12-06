# UI

Use for screen state, shared navigation, Material components and adaptive layout.

### DO put page actions and shared navigation with their respective owners

Let a View own its title, page actions and page scaffold. A shell owns shared navigation and
controls that apply across its branches or panes. It can select a branch action using routing
state. For nested scaffolds, check which scaffold owns insets, overlays and scroll notifications.

**Good**

```text
The shell renders shared navigation. The detail View builds its own toolbar.
```

**Bad**

```text
The shell inspects the child widget's type to find a page title and actions.
```

### DO watch application data through a ViewModel in every View and shared widget

Give screens with application state or operations a ViewModel. Let it invoke use cases
and expose display data, operation state and retry status.
Views, shells and their children watch the ViewModel provider or use `select` on it.
Keep direct subscriptions to readers, repositories and raw data providers out of widgets,
including subscriptions made with `ref.listen` or `StreamBuilder`. Use the ViewModel for
data lookups in callbacks too. A View can listen to the ViewModel for navigation and
transient feedback such as a SnackBar. Router configuration and local UI state stay in the UI.

Pass route identifiers from the route builder and ordinary presentation values to stateless
widgets. Avoid forwarding a whole ViewState or overriding a ProviderScope to pass a snapshot.
Keep data that must survive scrolling or tab changes subscribed at the screen level.
For independently loaded, reusable items, a keyed component ViewModel can share the underlying
read across consumers and release it with the last listener. Fixed content needs no ViewModel.

**Good**

```dart
// In the widget, select only the value used by this label.
final title = ref.watch(entryViewModelProvider(id).select((state) => state.title));
```

**Bad**

```dart
// In the widget, bypass the ViewModel and subscribe to the raw record.
final title = ref.watch(entryProvider(id)).value?.title;
```

### PREFER supported Material components for developer workflows

Use the adopted Material library and the [Material Design 3 skill](../../material-design-3/SKILL.md).
For mockups and implementation, consult the component's guidelines, specs and accessibility
guidance, including applicable Expressive changes. Verify the API available in the installed
package. An official deprecation, a feature missing from Flutter and a local design preference
are separate reasons for a decision. Keep action labels meaningful across layouts and preserve
accessible names for icon-only controls.

**Good**

```text
Choose a supported single-selection control and verify its keyboard and touch interactions.
```

**Bad**

```text
Copy a screenshot's rounded corners and infer that its component or behavior is required.
```

### DO centralize theme and breakpoint decisions

Read color and typography roles from the theme. Keep font configuration and license registration
with theme setup. Use the shared breakpoint classification. Measure a bounded region with
LayoutBuilder when deciding how many panes fit. Use MediaQuery for window-level navigation.

**Good**

```dart
final showsRail = Bp.of(context).isAtLeast(Bp.medium);
final fitsTwoPanes = Bp.fromConstraints(constraints).isAtLeast(Bp.expanded);
```

**Bad**

```text
Use the entire window width to size a content region whose navigation rail consumes part of it.
```

### DO use an exhaustive switch to render Riverpod AsyncValue states

Match AsyncData, AsyncError and AsyncLoading explicitly. Distinguish an empty result
from a pending read. Use the ViewModel's recovery state to distinguish an active retry
from a terminal error. Retain previous data only while the query inputs still match.

**Good**

```dart
return switch (state.result) {
  AsyncData(:final value) => buildContent(value, refreshing: state.isRetrying),
  AsyncError(value: final previous?) when state.isRetrying =>
    buildContent(previous, refreshing: true),
  AsyncError() when state.isRetrying => buildLoading(),
  AsyncError() => buildTerminalState(),
  AsyncLoading() => buildLoading(),
};
```

**Bad**

```dart
return state.result.when(data: buildContent, error: buildFailure, loading: buildLoading);
```

### DO show progress during automatic recovery

Follow the [retry policy](services.md) and the [M3 progress guidelines](../../material-design-3/references/articles/components/progress-indicators/guidelines.md).
During backoff and retry, keep usable content visible and show progress without a manual
Retry action or transient failure message. End the indication on success, cancellation or
terminal failure. Show actionable feedback when the user must intervene.

Center a circular indicator in the space awaiting content, including a single independently
retrying item's avatar slot. Use a linear indicator along the affected region's edge for
in-place refresh or form submission. Keep the same variant through a single operation.
Reserve space to prevent layout shifts and provide a localized accessibility label.
Use one indicator for a shared request, even when multiple panes consume it.

**Good**

```text
First load → centered circular indicator through retries → content.
Refresh → existing rows remain in place, with one linear indicator below the header.
```

**Bad**

```text
A transient refresh error clears the list and prompts the user to retry.
Each row shows a spinner for the same batch request.
```

### DO adapt action menus to the window and input method

For a button offering several actions, use a modal bottom sheet on compact windows and a
MenuAnchor on medium and wider windows. A single action can open its destination directly.
Preserve the actions and their order across presentations. Dismiss the menu or sheet before
opening another modal. Secondary-click context menus can open at the pointer.

**Good**

```text
The compact sheet and the wide anchored menu both dispatch the chosen command.
```

**Bad**

```text
A narrow pane in a wide window selects a different menu presentation from the rest of the window.
```

### PREFER dialog routes for forms with discardable drafts

Decide whether selecting a value commits it immediately or edits a draft. For an immediate
choice, the control itself completes the operation. For a confirmable choice, keep the
previous value until the user applies the draft. Use a typed dialog route for creation and
editing. For forms needing space, use a full-screen dialog on compact layouts and a standard
dialog where it fits. Keep validation and edits scoped to the open form.

**Good**

```text
Open editor → change selection → dismiss → reopen with the saved value.
Open editor → change selection → confirm → persist the new value.
```

**Bad**

```text
Selecting a draft value writes it immediately even though the dialog offers Cancel.
```
