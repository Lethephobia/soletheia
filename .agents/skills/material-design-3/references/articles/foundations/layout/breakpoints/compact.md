# Breakpoints — Compact

[Official article](https://m3.material.io/foundations/layout/breakpoints/compact) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

Layouts for compact   breakpoints  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints   are for screen widths smaller than 600dp.

*Illustration: Messaging app at a compact breakpoint.*

A compact breakpoint focuses on a single view

### Navigation

Use a navigation bar or modal expanded navigation rail.

Place navigation components close to the edge of the screen where they’re easier to reach.

*Illustration: Navigation bar and FAB are close to the bottom of a mobile app in a compact window.*

Place navigation elements near the bottom of a compact window so they’re easy to reach

### Panes

Use a single pane in compact layouts.

*Illustration: The single pane consumes most of the area in a compact window.*

- Single-pane layouts work best for compact breakpoints

### Spacing

Margins are 16dp from the leading and trailing edge of the window.

*Illustration: The left and right margins of a compact window pane are 16dp.*

In compact layouts, use 16dp margins

### Special considerations

A compact layout will need to transition dynamically to a medium or expanded layout when:

- A foldable device is unfolded

- A mobile device is rotated from portrait to landscape

- A tablet exits split-screen mode

- A product is resized to be larger in multi-window mode

- A free-form window is resized

*Illustration: 2 mobile layouts showing a messaging app with a 1-pane list and an expanded navigation rail.*

Compact layouts should dynamically transition to larger layouts when a device is unfolded or rotated
