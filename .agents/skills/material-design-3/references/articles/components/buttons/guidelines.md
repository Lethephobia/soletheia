# Buttons — Guidelines

[Official article](https://m3.material.io/components/buttons/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Buttons in various shapes and sizes.*

Buttons and icon buttons come in many shapes, styles, and sizes

### Usage

Buttons communicate actions that people can take. They are typically placed throughout the UI, in places like:

- Dialogs Dialogs provide important prompts in a user flow. More on dialogs

- Modal windows

- Forms

- Cards Cards display content and actions about a single subject. More on cards

- Toolbars Toolbars display frequently used actions relevant to the current page. More on toolbars

They can also be placed within   standard button groups  Standard button groups add interactions between adjacent buttons when they're pressed.   More on button groups  .

*Illustration: Video call app with prominent filled button to join and end a call.*

Use visually-prominent filled buttons for the most important actions

Buttons are just one option for representing actions in a product and shouldn’t be overused. Too many buttons on a screen can disrupt the visual hierarchy.

Consider placing additional actions in a   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rail  , set of   chips  Chips help people enter information, make selections, filter content, or trigger actions.   More on chips  , text links, or   icon buttons  Icon buttons help people take minor actions with one tap.   More on icon buttons  .

*Illustration: 1 button placed on bottom right of screen.*

**Do**

Use buttons for discrete actions

*Illustration: 3 buttons side by side on bottom of screen.*

**Don’t**

Don’t clutter your UI with too many buttons. Consider presenting low-priority actions in overflow menus or as icon buttons.

*Illustration: Filled button on menu screen.*

**Do**

A button container’s width is dynamically set to fit its label text

*Illustration: Filled button as wide as layout grid.*

**Do**

Button container width can be responsive, which allows it to stretch horizontally

*Illustration: Filled button with label text overflowing the container.*

**Don’t**

A button container’s width shouldn’t be narrower than its label text

*Illustration: Diagram of button styles and toggle behaviors.*

A: Default button; B: Toggle (unselected); C: Toggle (selected) for five button styles, in order of emphasis:

- Elevated button

- Filled button

- Filled tonal button

- Outlined button

- Text button

A   button group  Button groups organize buttons and add interactions between them   More on button groups   is a collection of buttons that relate to each other and can respond to one another. Both buttons and icon buttons can be used inside a button group.

In some cases, there are primary and secondary actions within a button group. Buttons with primary actions should have a higher visual emphasis through size, color, or shape.

More on button groups

*Illustration: Audio app with play, next, and back buttons.*

Different sized buttons in a button group help emphasize the main action from secondary actions

### Toggle buttons

Toggle buttons should be used for binary selections, such as Save or Favorite. When toggle buttons are pressed, they can change color, shape, and labels.

Toggle buttons should use an outlined icon when unselected, and a filled version of the icon when selected. If a filled version doesn’t exist, increase the weight instead.

By default, toggle buttons change from round to square when selected.

*Illustration: Toggle “stop” button in timer app.*

Use toggle buttons for binary actions

If the label changes on selected or unselected states, be mindful of the character count. Changing the label significantly is disruptive to the user and the page layout.

*Illustration: Toggleable “start” and “reset” buttons.*

**Do**

When using toggleable buttons, keep the label character count a similar length for both states

*Illustration: Toggleable “start” and “reset back to beginning” buttons.*

**Don’t**

The label length shouldn’t change dramatically to be longer or shorter

### Anatomy

*Illustration: 3 parts of a button.*

- Label text

- Container

- Icon (optional)

#### Label text

Label text is the most important element of a button. It describes the action that will occur if someone taps a button. It should be very brief, ideally 1–3 words.

Use sentence case, which only capitalizes the first word and proper nouns. This allows the text to distinguish proper nouns, for example: Book with Flights, not BOOK WITH FLIGHTS.

Don’t truncate or wrap label text. It should always be fully visible on a single line.

*Illustration: Button with label text “See all recipes.”*

**Do**

Use sentence case for button label text, capitalizing the first word and proper nouns

*Illustration: Button with wrapped label.*

**Don’t**

Don’t wrap text. For maximum legibility, label text should remain on a single line.

Buttons with the outlined and text color style depend on the colors to be recognizable from other text and elements. Use caution when putting these buttons next to visually similar elements, such as chips or large text.

*Illustration: Chips next to an outlined button, highlighting their similarities.*

**Caution**

The outlined button style is very similar to chips. Consider using a filled or tonal button instead.

#### Container

Button containers hold the label text and optional icon. Buttons with the text color style have a visible container only when hovered, focused, or pressed.

Buttons with a round shape have containers with fully rounded corners.

*Illustration: Round button.*

Round buttons have containers with fully rounded corners

Buttons with a square shape have containers with more subtle rounding that changes based on button size.

*Illustration: Square buttons with different radii.*

Square buttons have square containers and change radius as the button size changes

*Illustration: Button with the label text “Edit playlist” within the container.*

**Do**

A button’s width dynamically adjusts to the label text

*Illustration: Button with text larger than its container.*

**Don’t**

Avoid setting a fixed width smaller than the label text

#### Icon (optional)

Icons visually communicate the button’s action and help draw attention. They should be placed on the leading side of the button, before the label text.

*Illustration: Filled button with the icon to the left of the label in a left-to-right language.*

**Do**

Place the icon to the left of the label in buttons with text in left-to-right languages

*Illustration: Filled button with the icon to the right of the label in a right-to-left language.*

**Do**

Place the icon to the right of the label in buttons with text in right-to-left languages

*Illustration: Button with shopping cart icon and text label “Add to cart”.*

**Do**

Use icons that clearly communicate their meaning

*Illustration: Button with Plus icon vertically above the text label “Add to watch list”.*

**Don’t**

Don’t vertically align an icon and text in the center of a button

*Illustration: Button with two icons.*

**Don’t**

Don’t use two icons in the same button

### Color styles

#### Elevated style

The elevated button style is the same as the tonal button, but with a shadow.

To avoid overusing shadows, use the elevated style only when absolutely necessary, such as when the button requires visual separation from a visually prominent background.

*Illustration: Elevated button on a scrim background.*

Elevated buttons provide separation from a visually prominent background

Buttons at higher elevations typically have more emphasis in a design, and should be used sparingly. For high emphasis, consider the filled style instead.

*Illustration: Elevated button in a shopping experience.*

**Caution**

Higher elevation increases the emphasis of a button

#### Filled style

The filled button style has the most visual impact after the   FAB  Floating action buttons (FABs) help people take primary actions.   More on FABs  , and should be used for important, final actions that complete a flow, like Save, Join now, or Confirm.

*Illustration: Filled button reading “Make payment.”*

Filled buttons have high visual impact when used for important actions

Since they have such strong emphasis, the filled style should be used sparingly, ideally for only one action on a page.

In some cases, filled buttons can use tertiary colors.

*Illustration: Filled “pause” button in a music app.*

Filled buttons can be responsive to the layout grid and help emphasize main actions

#### Tonal style

The tonal button style is useful in contexts where a lower-priority button requires slightly more emphasis than an outline would give, such as Next in an onboarding flow. Tonal buttons use the secondary color mapping.

*Illustration: Shopping app with 2 tonal-style filled buttons.*

The tonal style has less emphasis than filled or emphasis

#### Outlined style

The outlined style is ideal for medium-emphasis buttons which contain actions that are important, but aren’t the primary action in a product.

Outlined buttons pair well with filled buttons to indicate alternative, secondary actions.

*Illustration: Outlined buttons for less important actions, including a back button and a button that reads “Next movie.”*

Outlined buttons contain less important supporting actions

Outlined buttons display a stroke around the button container, and have no fill by default.

They should be placed on simple backgrounds, not visually prominent backgrounds such as images or videos.

*Illustration: Outlined button for “add to cart” in shopping app.*

Outlined buttons display a stroke around the button container

*Illustration: Outlined button labeled Add to calendar on a pink/purple background.*

**Do**

Outlined buttons can be used on backgrounds with a color gradient

*Illustration: 2 photos, each with an outlined button with a custom fill.*

exclamation Caution Use caution when placing outlined buttons on top of images. Customizing the button to have a contrasting container fill can help ensure legibility of label text. Or, use a filled button instead.

#### Text style

The text button style should be used for the lowest priority actions, especially when presenting multiple options.

They should be placed on simple backgrounds, not visually prominent backgrounds such as images or videos. The container isn’t visible until someone interacts with the button.

Don’t underline the text button. Use hyperlinked body text instead to emphasize links. More on hyperlinks

*Illustration: Example calendar screen with 2 text buttons and 1 split button.*

Use text buttons for the lowest priority actions

Text buttons are often placed within components such as   cards  Cards display content and actions about a single subject.   More on cards  ,   dialogs  Dialogs provide important prompts in a user flow.   More on dialogs  , and   snackbars  Snackbars show short updates about app processes at the bottom of the screen.   More on snackbars  . Since text buttons don’t have a visible container in their default   state  States show the interaction status of a component or UI element.   More on states  , they don’t distract from nearby content.

However, since there’s no container, the label text color must always be recognizable from non-button text and elements.

*Illustration: Text button labeled “Retry” in a snackbar.*

Text button in a snackbar

*Illustration: Text button labeled “View album” on an album cover background.*

Text button against an image background

In cards, text buttons help maintain an emphasis on card content.

*Illustration: Text button labeled “Learn more” in an information card about sourdough bread.*

Text button in a card

Dialogs use text buttons because the absence of a container helps unify the action with the dialog text.

Align text buttons to the trailing edge of dialogs, on the right for left-to-right languages and on the left for right-to-left languages.

*Illustration: Modal dialog with the title “Subscribe to our newsletter?” and trailing buttons “Cancel” and “Subscribe”.*

Text buttons in a dialog

### Adaptive design

#### Resizing

When scaling layouts for large screen devices, buttons can adapt their visual presentation, size, alignment, and arrangement to fit different contexts and user needs.

Choose the best button position based on screen size.

*Illustration: Flights app in compact screen with buttons below flight information.*

Filled buttons are end-aligned below flight information in a compact window

*Illustration: Flights app in large screen with buttons to the left of flight information.*

Filled buttons are start-aligned beside flight information in a large window

The icon and label text in a button stay centered and grouped as the button's width changes.

*Illustration: 2 buttons with horizontally centered text labels.*

**Do**

Keep the icon and label text grouped and centered

*Illustration: 1 button with centered text label, 1 button with icon and label aligned to opposite edges.*

**Don’t**

Don't ungroup the icon and label text or let them anchor to opposite sides of the button

Buttons can be customized to change size and scaling behavior across different   breakpoints  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints  .

To avoid creating very long buttons in large windows, constrain button width or place buttons beside other elements.

*Illustration: Button width is over-stretched with screen width.*

**Don’t**

Don’t allow the button to stretch in a way that creates long, flat buttons with very little content inside

#### Presentation

The size and placement of buttons can change as parent containers, such as cards, adapt for larger screens.

Keep items, including buttons, in the same order between large and small screens to provide a consistent experience for screen readers and keyboard navigation.

*Illustration: 2 buttons scaling to accommodate different device sizes.*

Buttons can move in the layout, but elements should remain in the same order
