# Design for desktop — Components

[Official article](https://m3.material.io/foundations/desktop/components) · [Topic index](../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Adapt components for desktop experiences

Components like   navigation rails  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  ,   menus  Menus display a list of choices on a temporary surface.   More on menus  ,   side sheets  Side sheets show secondary content anchored to the side of the screen.   More on side sheets  ,   dialogs  Dialogs provide important prompts in a user flow.   More on dialogs  , and   carousels  Carousels show a collection of items that can be scrolled on and off the screen.   More on carousels   are optimized for larger screens and desktop inputs.

#### Don’t overstretch components

While full-width   buttons  Buttons let people take action and make choices with one tap.   More on buttons   and   text fields  Text fields let users enter text into a UI.   More on text fields   work well on mobile, they can feel imprecise on large screens. On desktop, maintain default component widths and padding, and don’t stretch these components to fill the pane.

#### Use navigation rails

If a mobile app uses a   navigation bar  Navigation bars let people switch between UI views on smaller devices.   More on navigation bars  , switch to a navigation rail at   medium breakpoints  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   and above.

At   extra-large breakpoints  Window widths 1600dp and larger, such as ultra-wide monitors.   More on extra-large breakpoints  , consider expanding the navigation rail by default to improve label readability.

*Illustration: A collapsed navigation rail in a clock app expands and shows more menu items.*

Use navigation rails at medium breakpoints and above, and consider expanding them by default at extra-large breakpoints

#### Replace bottom sheets

On mobile,   bottom sheets  Bottom sheets show secondary content anchored to the bottom of the screen.   More on bottom sheets   are easy to reach, and their attachment to the device edge and scrim creates an immersive view.

However, on desktop, bottom sheets often require excessive cursor travel and can obstruct primary content. For an improved desktop experience, consider replacing bottom sheets with:

- Context menus

- Side sheets

- Dialogs

If using a bottom sheet on desktop, it must be detached from the bottom edge of the window.

*Illustration: Mobile map UI with a bottom sheet anchored to the bottom edge with 6 actions.*

Bottom sheets provide an easy-to-reach view on mobile devices

##### Context menus

Use right-click   context menus  Context menus provide actions for a specific element, like an image or highlighted text, and usually open with a secondary click.   More on menus   when replacing bottom sheets triggered by press-and-hold or overflow actions on mobile.

*Illustration: Satellite map on desktop with a context menu with 5 actions next to a pointer cursor.*

Replace press-and-hold bottom sheets with right-click context menus on desktop

##### Side sheets

Use a   side sheet  Side sheets show secondary content anchored to the side of the screen.   More on side sheets   with no scrim to show complex tools or configuration panels on desktop without obstructing the main content.

*Illustration: Satellite map on desktop with a side sheet with 6 location options.*

On desktop, use side sheets to display tools or configuration panels alongside the main content

##### Dialogs

Use a   dialog  Dialogs provide important prompts in a user flow.   More on dialogs   when replacing modal bottom sheets that require a decision, since attention on desktop is focused higher on the screen.

*Illustration: Satellite map on desktop with a centered dialog displaying pin coordinates and 2 action buttons.*

On desktop, use a dialog to keep important decisions in the person's line of sight

#### Ensure carousels work with desktop inputs

For better cursor and keyboard interaction control,   carousels  Carousels show a collection of items that can be scrolled on and off the screen.   More on carousels   can display direct targets for navigation when   hovered  A hover state communicates when a user has placed a cursor above an interactive element.   More on hover state  .

Only hero carousels have built-in next and previous actions. If adding these buttons to other carousels, they should appear when the carousel is hovered or focused.

Consider adding a Show all button near the carousel to give people a persistent way to view all items.

*Illustration: Photo carousel on desktop that scrolls horizontally. When a pointer hovers on it, previous and next buttons appear at the leading and trailing edges.*

When hovered, a multi-browse carousel can show next and previous buttons

Hero and full-screen carousels can also include pagination dots for quicker navigation.

*Illustration: Photo carousel on desktop with a hero-centered item and dot pagination showing 5 total items.*

A hero-centered carousel can show dot pagination

##### Scrolling carousels on desktop

People can use a mouse wheel to scroll vertical hero carousels, or hold Shift to scroll horizontal carousels. On touchpad, people can scroll using a two-finger swipe. A single-pointer alternative is also required.
