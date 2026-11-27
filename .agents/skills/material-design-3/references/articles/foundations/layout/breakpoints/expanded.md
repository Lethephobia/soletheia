# Breakpoints — Expanded

[Official article](https://m3.material.io/foundations/layout/breakpoints/expanded) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

Layouts for expanded   breakpoints  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints   are for screen widths from 840dp to 1199dp.

*Illustration: Supporting pane layout of a video app. The large, primary pane has the video, title, and actions. The secondary pane has queued videos.*

Two-pane layouts are often best for expanded breakpoints

### Navigation

Place navigation components close to edges of the window where they’re easier to reach. Use a   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  , either collapsed or expanded.

The navigation rail can be hidden in secondary destinations as long as the primary destination can still be accessed using a back button.

For sorting, filtering, or secondary navigation, use tabs or other components directly in the pane.

*Illustration: The navigation area is a vertical bar at the left of the screen. To its right, the body pane fills the rest of the window.*

- Navigation area

- Single pane

### Panes

Use a single-pane or two-pane layout.

A two-pane layout is often best for expanded breakpoints. However, a single-pane layout can work when displaying visually- or information-dense content, such as videos.

*Illustration: A single pane covers most of the expanded screen except for the navigation area and margins.*

At an expanded breakpoint, reserve single-pane layouts for information-dense content

When using a fixed-and-flexible layout, the fixed pane should have a width of 360dp by default.

*Illustration: A 2-pane layout at an expanded breakpoint. The fixed pane starts at 360dp, then expands to a single-pane layout.*

In a fixed-and-flexible layout, the fixed pane is 360dp by default

A split-pane layout uses two flexible panes and visually centers the spacer by default.

*Illustration: A nav rail and a pane fill 50% of the window. A second pane fills the remaining 50%.*

The navigation and first pane are 50% of the window width to keep the spacer visually centered

### Spacing

Expanded layouts have a leading and trailing margin of 24dp.

The spacer between panes is 24dp.

*Illustration: 2 pane layout with 24dp margins and 24dp space between panes.*

Use 24dp for margins and spacer in an expanded layout

### Special considerations

An expanded layout will need to transition dynamically to a compact or medium layout when:

- A foldable device is folded

- A tablet is rotated from landscape to portrait

- The app goes from full-screen to split-screen

- Multi-window mode is initiated

- A free-form window is resized

*Illustration: Email app moves from 2-pane expanded layout to medium to 1-pane small layout.*

Consider how an expanded layout should change at medium and compact breakpoints
