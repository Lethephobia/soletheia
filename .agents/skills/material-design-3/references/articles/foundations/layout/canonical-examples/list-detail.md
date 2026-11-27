# Canonical layout examples — List detail

[Official article](https://m3.material.io/foundations/layout/canonical-examples/list-detail) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

Many layouts can be split into a list view and a detail view.

Key use cases for this layout include parent-child pairings of information like:

- Text message + conversation

- File browser + open folder

- Musical artist + album detail

- Settings + category detail

- Email inbox + selected email

*Illustration: An email app in a list-detail layout at a medium breakpoint.*

- List

- Detail

### Usage

Use the list-detail layout for quickly accessing details of an item from a long list of content.

Examples include:

- Showing a series of conversations and a text message

- Browsing files and seeing their details

- Browsing multiple albums and seeing individual track information

*Illustration: Several stacked cards make up the list area on the left pane, while the detail area is a single section on the right pane.*

Simplified diagram of:

- List area

- Detail area

#### Dividing space

*Illustration: Compact windows have 1 pane, while medium and expanded windows can have 2 panes for list-detailed views.*

The most basic list-detail views for compact, medium, and expanded layouts

A list-detail layout uses two panes. Depending on the breakpoint, the two panes may appear together in the same layout or across separate layouts.

List-detail layouts use the same pane guidance as all single and two-pane layouts, including special behavior for foldables.

| Breakpoint (dp) | Visible panes |
| --- | --- |
| Compact (0-599) | 1 pane |
| Medium (600-839) | 1 (recommended) or 2 panes |
| Expanded (840+) | 2 panes |
| Large (1200-1599) | 2 panes |
| Extra-large (1600+) | 2 panes |

### Across breakpoints

#### Compact

- Use a single-pane layout

- Only one view is visible at a time, either list or detail

*Illustration: Single-pane layout on 3 devices at compact breakpoints.*

- Phone in portrait orientation

- Closed foldable

- Tablet in split-screen mode

#### Medium

- Use a single-pane layout for information-dense content or deep focus

*Illustration: Single-pane layout on a foldable open flat and a tablet in portrait orientation.*

- Foldable open flat

- Tablet in portrait orientation

- Use a two-pane layout to browse collections and switch between items quickly

- To maximize horizontal space for two-pane layouts, use a bottom navigation bar Navigation bars let people switch between UI views on smaller devices. More on navigation bars or modal navigation rail Navigation rails let people switch between UI views on mid-sized devices. More on navigation rails

*Illustration: 2-pane layout on a foldable open flat and a tablet in portrait orientation.*

- Foldable open flat

- Tablet in portrait orientation

#### Expanded, large, & extra-large

- Use a two-pane layout

*Illustration: 2-pane layout on a phone and tablet, both in landscape orientation.*

- Phone in landscape orientation

- Tablet in landscape orientation

### Behavior

#### Single vs two-pane

- Back button: Appears in detail view only for single-pane layouts

- Selected state: Appears only in list view for two-pane layouts

- Visual focus: Use explicit and implicit grouping to direct focus in two-pane layouts

*Illustration: A 2-pane layout shows a selected list item. A single-pane layout uses a Back button to return to the list.*

- Use a selection state in two-pane layouts only

- Use a back button in single-pane layouts only

#### Transitioning between layouts

The amount of available space is dynamic and changes based on how someone uses a device, such as rotating or unfolding it, or entering multi-window mode.

*Illustration: Device rotating from landscape to portrait mode, reducing layout panes from 2 to 1.*

A two-pane layout adapts to a single-pane layout when a device rotates from an expanded to medium breakpoint

##### No selected list item

A single-pane layout shows a list view, while a two-pane layout shows placeholder content in the detail pane.

In some cases, such as multi-select, the most recently used pane should stay visible when switching to single-pane layout.

*Illustration: No item selected on a folded device. When unfolded, the detail pane is empty.*

If no item is selected when a foldable opens, the detail pane displays an empty state

##### Selected list item

When switching from a single- to two-pane layout, both panes should be shown and the selected item’s details are visible.

When going from a two- to single-pane layout, the view depends on the product:

- The detail pane should typically show in a single-pane layout, and an app bar appears

- If the product supports selection without deep navigation, like multi-select, the list view can show with the item selected

- Consistency is key: If a layout showed the list view previously, it should return to that view when returning to a single pane

*Illustration: Item selected on a folded device. When unfolded, the detail view shows the item.*

If an item is selected when a foldable opens, the detail pane shows that item

*Illustration: Item selected on an unfolded device. When folded, only the detail view shows.*

When a foldable closes with an item selected, the single pane shows the detail view

##### Persistent states

In most cases, a state should be saved when navigating between detail views. This includes read and unread content.

*Illustration: Scroll position is kept after folding or unfolding the device.*

Detail views should retain their scroll position when navigating to other items
