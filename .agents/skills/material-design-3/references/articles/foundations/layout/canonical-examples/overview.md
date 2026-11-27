# Canonical layout examples — Overview

[Official article](https://m3.material.io/foundations/layout/canonical-examples/overview) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

Canonical layout examples demonstrate how to implement the layout   scaffold  A scaffold is a fundamental UI design structure that provides a standard platform for assembling key screen components.   More on scaffold  . They’re also available in code to provide a strong starting point for your product.

Each layout example considers common use cases and components to address expectations and user needs for how products adapt across   breakpoints  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints   (previously window size classes).

*Illustration: A messaging app on desktop mapping bar, rail, and pane regions.*

A layout scaffold can include bar, rail, and pane regions

### Availability & resources

| Type | Resource | Status |
| --- | --- | --- |
| Design | M3 Design Kit (Figma) | Available |
| Implementation | Jetpack Compose: Canonical layouts | Available |
| Android Views (MDC-Android): Canonical layouts | Available |  |

### Examples

There are three canonical layout examples: feed, list-detail, and supporting pane. Each example has configurations for compact, medium, and expanded breakpoints.

Use these canonical examples as a starting point to create layouts for a product.

#### Feed

Use a feed layout to arrange elements like cards in a configurable grid for a quick, convenient view of a large amount of content.

More on feed layouts

*Illustration: A course list in a feed layout at a medium breakpoint. 8 cards in a single pane, with bar above and leading rail.*

#### List-detail

Use a list-detail layout to display explorable lists of items alongside each item’s details. This layout divides the window into two side-by-side panes.

More on list-detail layouts

*Illustration: List-detail layout of a messaging app. Pane 1 lists all conversations. Pane 2 shows the selected message.*

#### Supporting pane

Use a supporting pane layout to organize content into primary and secondary sections:

- Primary display area: Contains the main content and occupies the majority of the window (typically about two-thirds)

- Secondary display area: Presents supporting content in a panel that takes up the remainder of the space

More on supporting pane layouts

*Illustration: Supporting pane layout. The primary pane shows course details. The secondary pane lists “Lessons in this course”.*

### Advanced custom layouts

To create a custom layout, build on top of canonical layouts or layer   scaffold  A scaffold is a fundamental UI design structure that provides a standard platform for assembling key screen components.   More on scaffold   elements.

#### Layering

Use the levitate adaptive strategy to create a layered layout. Layering panes above other content can create a focused, task-oriented experience such as:

- Reviewing a shopping basket

- Responding to comments

- Creating a calendar event

*Illustration: Custom layout. A shopping basket floats above a clothing product page.*

Layering panes helps people focus on a specific task
