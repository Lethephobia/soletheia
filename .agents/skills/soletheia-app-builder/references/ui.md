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

### DO give screens with application state or operations a ViewModel

Expose the screen's data and operation state through its ViewModel. A component that needs
state watches the relevant provider or selects the fields it renders. Pass route identifiers
from the route builder and ordinary presentation values to stateless widgets. Keep navigation
and transient feedback such as a SnackBar in the View. Fixed content can use a plain widget.

**Good**

```text
A route passes the record ID. The editing component watches the ViewModel for that ID.
On submit, the ViewModel runs the use case. The View uses the result to show feedback.
```

**Bad**

```text
Every child accepts the entire ViewState only to forward it to the one field that reads it.
A page creates a ProviderScope override solely to pass its current snapshot down the tree.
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

Match AsyncData, AsyncError and AsyncLoading explicitly. When refreshing the same query,
preserve the intended presentation of previous data. Keep first-load, failure and empty
results distinguishable.

**Good**

```dart
return switch (result) {
  AsyncData(:final value) => buildContent(value),
  AsyncError() => buildFailure(),
  AsyncLoading() => buildLoading(),
};
```

**Bad**

```dart
return result.when(data: buildContent, error: buildFailure, loading: buildLoading);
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
