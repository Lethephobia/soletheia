# Design for desktop — Interaction

[Official article](https://m3.material.io/foundations/desktop/interaction) · [Topic index](../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Support desktop interactions & inputs

People navigate desktop apps using touch, pointer devices, and physical keyboards. To make sure interactions like drag and drop, zoom, and refresh work across inputs:

- Provide single-click controls

- Support keyboard shortcuts

- Show clear hover and focus states

### Drag & drop

Drag and drop allows people to quickly move or copy files, text,   cards  Cards display content and actions about a single subject.   More on cards  ,   list  Lists are continuous, vertical indexes of text and images.   More on lists   items, or   input chips  Input chips represent discrete pieces of information entered by a user, such as Gmail contacts or filter options within a search field.   More on input chips  .

#### Provide clear visual feedback

Use Material   states  States show the interaction status of a component or UI element.   More on states   to give clear feedback throughout a drag-and-drop interaction:

- When dragging starts, apply the dragged state A dragged state communicates when a user presses and moves an element. More on dragged state and elevation Elevation is the distance between two surfaces on the z-axis. More on elevation to create depth and focus

- Make the dragged item translucent so drop targets are visible beneath it

- Highlight valid drop targets with a border or insertion point when an item hovers above them

All drag-and-drop actions should include a single-click alternative, like a +   icon button  Icon buttons help people take minor actions with one tap.   More on icon buttons   that opens a   menu  Menus display a list of choices on a temporary surface.   More on menus   to upload an image without dragging.

*Illustration: Laptop with photo and chat apps open. A hand cursor drags a semi-transparent photo tile into the chat attachment field.*

Represent dragged items with translucent images to keep drop targets visible

#### Show clear error states

Display a prohibitive cursor symbol when hovering over invalid drop targets.

If an item is dropped where the action can't be completed, it should return to its original location or visually dissolve.

*Illustration: A cursor with a red blocked badge drags a photo tile over a read-only pane in a desktop photo app.*

Display a prohibitive cursor symbol over invalid drop targets

#### Make pointer dragging instant

Pointer dragging should be instantaneous, unlike touch interactions that often require a long press.

*Illustration: On a laptop, a clock app time is dragged and dropped instantly into a new location, compared to a long press on mobile.*

Pointer drag interactions should be performed instantly

### Zooming & panning

Support zooming and panning across pointer, keyboard, and touch inputs so people can efficiently navigate large-scale content.

#### Provide multiple ways to zoom

On desktop, people should be able to zoom with keyboard shortcuts, scroll actions, and touch gestures:

- Zoom-first content: Scroll to zoom in and out on a map

- Pan-first content: Hold Control or Cmd while scrolling a canvas

- Single-pointer control: Include dedicated + and - icon buttons

- Touchpads: Support a two-finger pinch-to-zoom gesture

*Illustration: Satellite map window with a location card, and trailing zoom + and - icon buttons.*

Include dedicated + and - buttons as an accessible single-pointer zoom alternative

#### Adapt panning interactions

For zoom-first content, people should be able to pan by clicking and dragging with a mouse or touchpad once zoomed in.

For pan-first content, people should be able to pan by:

- Scrolling vertically, or holding Shift and scrolling horizontally

- Swiping with two fingers on a touchpad

*Illustration: Satellite map window showing a pointer over alpine terrain. The map is zoomed in then pans.*

People should be able to swipe, scroll, or click and drag to pan zoomed-in content

### Secondary actions

To save screen space and reduce visual complexity on desktop, consider hiding secondary actions and revealing them only when necessary.

#### Use context menus

A   context menu  Context menus provide actions for a specific element, like an image or highlighted text, and usually open with a secondary click.   More on menus   helps people maintain focus in the main window during element-specific tasks, like copy and paste.

Context menus should open with a secondary click, a long press, or an overflow icon button.

*Illustration: Satellite map window showing a floating menu of 6 actions beside the pointer and a trailing location card.*

Context menus open with a secondary click, a long press, or an overflow icon

#### Reveal actions on hover

Secondary actions can also appear when a cursor or stylus hovers over an area.

Don’t use hover as the only way to access these actions.

*Illustration: On a satellite map, a hand cursor hovers over Tremorgio Lake to reveal a location card with a "Save to atlas" button.*

Secondary actions can appear on hover

### Making multiple selections

Multi-select helps people complete bulk actions.

On desktop, people can use the following pointer and keyboard interactions to select multiple items:

- Select one-by-one: Control + click. or Cmd + click (Mac)

- Select a range: Shift + click

- Select a group: Click + drag

- Select all: Control + A, or Cmd + A (Mac)

*Illustration: Desktop journal app with 3 items selected.*

People can select multiple items using Shift + click

### Refreshing

When designing a refresh action, make sure to consider all input types.

On desktop, people can refresh a page by pressing Control + R, or Cmd + R on Mac.

Include a dedicated button so people using non-touch pointer devices or assistive technologies can refresh content with a single click.

*Illustration: Browser window showing a course page with a selected reload icon in the search bar.*

Include a dedicated button for people to refresh content
