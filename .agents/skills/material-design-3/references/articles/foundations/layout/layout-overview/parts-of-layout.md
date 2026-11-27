# Layout overview — Parts of layout

[Official article](https://m3.material.io/foundations/layout/layout-overview/parts-of-layout) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Parts of layout

#### Windows

A window frames and contains an app or product.

Many systems support multi-window views, which display multiple apps at once.

Multi-window support guide for Android

*Illustration: Stacked windows with a single taskbar underneath.*

Two windows can be shown at once with a taskbar underneath

On desktop, windows can be resized and moved around freely. They should adapt to various screen sizes.

More on adaptive design

*Illustration: 2 overlapping desktop windows.*

Windows can be moved around, resized, and adapt to different screen sizes

#### Grids

The layout grid is the foundation for every layout. It provides a structural framework for organizing components, content, and actions.

Use the grid to:

- Group related information in columns

- Apply spacing consistently

- Create focal points for primary actions

- Align building blocks like bars, rails, and panes

More on grids

*Illustration: Side-by-side compact and expanded windows with different grid spacing.*

Column count, width, and spacing dynamically adjust to different breakpoints

### Layout scaffold

#### Bars

Bars help people navigate through a product. Use bars to:

- Frame the main content

- Contain an app bar App bars contain page navigation and information at the top of a screen. More on app bars or navigation bar Navigation bars let people switch between UI views on smaller devices. More on navigation bars

- Span one or multiple panes

More on bars

*Illustration: A photo app with an app bar below the safety region.*

1. App bars are placed at the top of the screen to help people navigate by providing a description of the screen and 1–2 essential actions, like search or back navigation

#### Rails

Rails are the next level in layout after bars, filling the perimeter space surrounding panes, or floating above them. They contain key elements such as   navigation rails  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  ,   toolbars  Toolbars display frequently used actions relevant to the current page.   More on toolbars  , chat inputs,   FABs  Floating action buttons (FABs) help people take primary actions.   More on FABs  , and other primary controls.

More on rails

*Illustration: Mobile layout with a toolbar, and a desktop layout with a start-aligned navigation rail.*

- On mobile, the rail region can contain a toolbar

- On desktop, the rail region can contain the navigation rail

#### Panes

Just like panes of glass that make up a window in the real world, panes in Material make up most of the layout in a window.

All content must be in a pane. A layout can contain 1–3 panes of various widths, which adapt dynamically to the   breakpoint  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints   (formerly window size class) and the person’s language setting. For right-to-left (RTL) languages, navigation components will be on the right.

People can navigate to or between panes. Presenting multiple panes at once can make a product more efficient and easier to use.

More on panes

*Illustration: 2-pane layout on a tablet.*

- First pane

- Second pane

##### Containment

On most devices, panes can blend in with the background. This is called implicit grouping, and helps show relationships between panes.

Explicit grouping uses distinct colors or outlines to visually delineate content.

More on spacing to group content

*Illustration: 2 panes in an email app, with the same color as the background.*

In multiple-pane layouts, use color to show emphasis and close spacing to group related content

In spatial environments, panes use a container color to separate them from the passthrough or virtual environment.

*Illustration: 2-pane layout in a spatialized environment, with a virtual reality background.*

Use contrast between panes and the background to create a spatial effect in XR

#### Drag handles

Drag handles can be used to resize panes in a layout. They can:

- Adjust the width of flexible panes

- Fully collapse and expand fixed panes to quickly switch between a single and two-pane layout

*Illustration: A drag handle is used to collapse a two-pane layout into a single-pane layout.*

Drag handles can adjust pane size in a list-detail layout

#### Rulers

Rulers are a set of global alignment lines. They help to align elements across all layers of the layout.

How to implement rulers in Compose

*Illustration: A 2-pane email in box, with rulers.*

Rulers ensure global alignment across a product, keeping margins and placement consistent
