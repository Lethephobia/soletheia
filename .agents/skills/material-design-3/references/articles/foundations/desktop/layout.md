# Design for desktop — Layout

[Official article](https://m3.material.io/foundations/desktop/layout) · [Topic index](../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Adaptive desktop layouts

Desktop apps typically open at medium or large   breakpoints  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints   and can expand to extra-large. The quality bar is higher because of the larger window sizes and people’s expectation for greater information density. Make sure the app makes good use of the expanded space.

Use these guidelines to scale a mobile app to a desktop layout.

#### Use adaptive pane layouts

Consider using multi-column or multi-pane layouts for   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints  ,   large  Window widths 1200dp to 1599dp, such as desktop.   More on large breakpoints  , and   extra-large breakpoints  Window widths 1600dp and larger, such as ultra-wide monitors.   More on extra-large breakpoints   to show more content at once.

If keeping a single pane on desktop, cap and center the content width to avoid looking like a stretched phone UI.

More on pane layouts

*Illustration: A mobile app shown on desktop is capped and centered on the screen.*

Cap and center content in single-pane layouts to avoid stretched views

#### Consider navigation & usability

Start with Material canonical layouts to automatically adapt mobile layouts to fill the available space on desktop. These make app navigation simple and predictable:

- Feed: For long scrolling pages of content

- List-detail: For selecting and opening an item, like chat or email

- Supporting pane: For showing additional tools or supporting information

More canonical layout examples

*Illustration: A desktop app has an expanded navigation rail and a supporting pane with a list of “Lessons in this course.”*

Add columns or panes to support faster navigation and richer workflows

#### Adapt components

Material components can adapt their layout across breakpoints to optimize space and support mouse and keyboard inputs.

For example, at medium and larger breakpoints, changing the   navigation bar  Navigation bars let people switch between UI views on smaller devices.   More on navigation bars   to a   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails   gives more vertical space to the content.

More on adapting components for desktop

*Illustration: A clock timer mobile UI has a navigation bar which switches to a navigation rail on a tablet.*

A navigation bar on mobile should adapt to a navigation rail in larger windows
