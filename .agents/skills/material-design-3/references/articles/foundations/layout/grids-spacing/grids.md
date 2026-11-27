# Grids & spacing — Grids

[Official article](https://m3.material.io/foundations/layout/grids-spacing/grids) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

- Layouts in Material are based on a grid that adapts across all breakpoints Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes). More on breakpoints (previously window size classes)

- Parts of the layout scaffold A scaffold is a fundamental UI design structure that provides a standard platform for assembling key screen components. More on scaffold like rails and panes are positioned on this grid to create consistent adaptive layouts

- The structure and spacing values used in a grid can add personality to a product’s layout

### How to use grids

#### Start with placing grid columns

Grids adapt across   breakpoints  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints  . As the size increases, column count, width, and spacing change as well.

*Illustration: A mockup of grid columns, showing compact, medium/expanded, and large/extra-large breakpoints.*

The number and size of columns changes based on breakpoints

When moving between sizes, column count may increase to show more content or controls.

*Illustration: A course listing on a compact screen, with 4 columns.*

On compact screens, fewer columns are used to create a focused layout

*Illustration: A course listing on a foldable screen, with 8 columns.*

As screen size increases, for example when a foldable screen is unfolded, additional columns allow for a richer layout

#### Place bars & rails

Populate regions of the layout   scaffold  A scaffold is a fundamental UI design structure that provides a standard platform for assembling key screen components.   More on scaffold   that are closest to the edges of the screen’s usable space first. This may include:

- Bars like the navigation bar Navigation bars let people switch between UI views on smaller devices. More on navigation bars and rail Navigation rails let people switch between UI views on mid-sized devices. More on navigation rails

- Components like toolbars Toolbars display frequently used actions relevant to the current page. More on toolbars and app bars App bars contain page navigation and information at the top of a screen. More on app bars

*Illustration: A compact screen with a toolbar highlighted.*

The bar region can contain a toolbar

*Illustration: A large screen with a leading navigation rail highlighted.*

The rail region on larger screens usually contains a navigation rail

#### Place panes

Next, populate the main region of the screen with panes with content and components, based on available space and structure.

See the canonical layout examples for ideas on which panes are appropriate for a product.

*Illustration: Mobile UI with 1 pane. Foldable UI with 2 panes in a supporting pane layout.*

- Primary pane

- Supporting pane

### Rulers & alignment

Rulers are a set of recommended global alignment lines that help create consistent focal points in a product, while keeping content and components consistently aligned.

How to implement rulers in Compose

*Illustration: 1 compact and 1 desktop UI mapping rulers.*

- Margin

- Bar or safety region

- Title

- Content 1

- Content 2

- Content 3

- Content 4

- Bar or safety region

- Rail

#### Bar & safety rulers

Bar and safety rulers reserve space for system UI elements like the status bar and gesture navigation.

They ensure actionable content like   app bars  App bars contain page navigation and information at the top of a screen.   More on app bars   aren’t covered by system UI.

*Illustration: 2 mobile UIs showing bar and safety rulers at the top and bottom.*

Bar and safety rulers align to the edges of a screen’s usable space, providing a reference for where system UI like the status bar or gesture navigation appear

#### Title rulers

The title ruler creates consistency for the screen’s title, aligning the text, icons, and other components in an app bar.

*Illustration: 1 mobile and 1 desktop UI showing title rulers.*

The title ruler aligns with the title in an app bar

#### Content rulers

Use content rulers to align and anchor key content, such as headlines and   carousels  Carousels show a collection of items that can be scrolled on and off the screen.   More on carousels  .

- First content ruler: Emphasizes major blocks like hero images, headlines, or primary components

- Secondary rulers: Determine where supplementary text or actions begin

*Illustration: 1 mobile and 1 desktop UI showing content rulers.*

Content rulers offer flexible alignment options to help create a consistent layout across a product

*Illustration: Carousel and text resizing to align with content rulers, creating a structured layout.*

Realigning primary components or content to a content ruler can create strong hierarchy and visual rhythm across a product

#### Ruler options

Margin rulers come with some wiggle room to determine how tight or loose a product’s content feels on-screen. The standard ruler can be adjusted to the left or right.

Choosing a narrower or wider margin can create or remove negative space, or create expressive moments in a content-forward product.

*Illustration: Mobile UI showing a recipe layout where text margins narrow while the hero photo expands.*

Margin rulers can adjust to create more or less negative space

Rulers can also be used to create more immersive experiences. For example, a photo grid can take the full width of the screen, while components like   search  Search lets people enter a keyword or phrase to get relevant information.   More on search   use wider margins.

*Illustration: Mobile UI for a photo app showing a full-width image grid and a search bar with wide margins.*

Rulers allow components and media to use different margin widths
