# States — Applying states

[Official article](https://m3.material.io/foundations/interaction/states/applying-states) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Enabled

An enabled state communicates an interactive component or element. Enabled states use the default styling for each interactive component.

*Illustration: Enabled state of 4 components.*

Enabled states for:

- Button

- FAB

- Switch

- Text field

### Disabled

A disabled state communicates when a component or element isn’t interactive. This state is visually communicated through color changes and reduced elevation.

Disabled states don't need to meet Material's contrast requirements.

*Illustration: Low opacity solitary button labeled disabled, indicates a disabled/inoperable state.*

Disabled button

Disabled states are inherited by action, selection, and input components:

- Buttons

- Cards

- Checkboxes

- Chips

- List items

- Radio buttons

- Switches

- Text fields

*Illustration: Inoperable state of 4 components.*

Disabled states for:

- Checkbox

- Icon button

- Radio button

- Segmented button

Disabled states aren't inherited by communication, containment, navigation, and some actions components:

- App bars

- Badges

- Dialogs

- Floating action buttons (FABs)

- Menus

- Navigation bar, drawer, and rail

- Sheets

- Tabs

- Tooltips

*Illustration: Screen erroneously showing edit FAB in inoperable state, though the edit function is unavailable.*

**Don’t**

If the action represented in the FAB is unavailable, the FAB shouldn't appear

#### Behavior

Disabled components can’t be focused, dragged, or pressed, and they don’t change state when tapped or hovered over.

*Illustration: A cursor moves over and clicks on an disabled/inoperable button and the button doesn’t change.*

A disabled button doesn’t inherit hover or other state layers

There can be any number of disabled states in a layout.

*Illustration: Disabled components on a screen.*

- Disabled redo icon button

- Disabled checklist icon button

### Hover

Hover states are initiated by the user pausing over an interactive element using a cursor.

The lower-emphasis surface overlay for hover states can be applied to the entire component, elements within a component, or as a circular shape over part of the component.

*Illustration: Cursor moves toward button which reads “enabled” and when the cursor touches the button text changes to “hovered.”*

Hovered button

Hover states are inherited by action, selection, and input components:

- Buttons

- Cards

- Checkbox

- Chips

- Date and time pickers

- List items

- Slider

- Switch

- Text fields

*Illustration: Hover state of 4 components.*

Hovered states for:

- FAB

- Icon button

- Chip

- Segmented buttons

Hover states aren’t inherited by communication, containment, or navigation components:

- App bars

- Badges

- Dialogs

- Menus

- Navigation bar, drawer, and rail

- Sheets

- Tabs

*Illustration: Mobile screen with the whole app bar wrongly in hover state.*

**Don’t**

The individual components that are actionable within the app bar inherit hover states, not the whole app bar

#### Behavior

Hover states are initiated by the user pausing over an interactive element using a cursor.

*Illustration: Button’s text“Enabled” changes to“Hovered” when cursor moves over the button.*

Hover states appear and disappear using a low-emphasis animated fade

Hover states can be combined with focused, activated, selected, or pressed states.

*Illustration: Filter chip text matches state as it's unselected, hovered, and selected by a cursor.*

A selected filter chip in both selected and hover states

There can only be one hover state at a time in a layout.

*Illustration: Hover state moves from one card to another with cursor movement.*

Hover state can only be on one element at a time based on cursor position

### Focused

A focused state communicates when a user has highlighted an element using a keyboard or voice. Focus states apply to all interactive components.

The higher-emphasis surface overlay for focused states can be applied to the entire component, elements within a component, or as a circular shape over part of the component.

*Illustration: A button in focused state.*

Focused button

Focus states are inherited by action, selection, and input components:

- Buttons

- Cards

- Checkbox

- Chips

- Date and time pickers

- List items

- Selection controls

- Text fields

*Illustration: Focus state of 4 components.*

Focused states for:

- FAB

- Icon button

- Chip

- Segmented buttons

Focus states aren’t inherited by most communication, containment, or navigation components:

- App bars

- Badges

- Banner

- Card

- Dialogs

- Navigation bar, drawer, and rail

- Sheets

*Illustration: Mobile screen showing entire app bar in focus state, which is an error.*

**Don’t**

The individual components that are actionable within the app bar inherit focus states, not the whole app bar

#### Keyboard focus indicator

Many people use the Tab key or other shortcut to navigate the interactive elements of a web page, like links, buttons, and chips.

When an element is tabbed to, it appears in its focused state with a ring-like keyboard focus indicator. This indicator helps web users know where they are on the page.

While focused, an element can be acted on with the keyboard.

*Illustration: A single filled button in focused state, displaying the keyboard focus indicator.*

Keyboard focus indicator for a filled button

#### Behavior

Focus states are initiated by the user by pressing the Tab key on the keyboard (or equivalent).

Focus states can be represented in combination with hover, activated, or selected states.

*Illustration: A single filter chip simultaneously in selected state and focus state.*

A selected filter chip in both selected and focused states

There can only be one focus state at a time in a layout.

*Illustration: Cursor moving from one card in focus state to another card moves the focus state to the second card.*

A focus state applied to one card at a time

### Pressed

A pressed state communicates a user-initiated tap or click via cursor, keyboard, or voice input. This state applies to all interactive components.

Pressed states trigger a change in composition and should be high-emphasis.

A ripple overlay signifies a pressed state. It can be applied to an entire component or elements within a component, or as a circular shape over part of the component.

*Illustration: Button using a ripple overlay to signify it’s in a pressed state.*

Pressed button

Some components, such as buttons or cards, can inherit elevation to signify a pressed state.

*Illustration: Button using elevation to signify it’s in a pressed state.*

Pressed button with elevation

Pressed states are inherited by action, selection, and some containment components:

- Buttons

- Cards

- Checkbox

- Chips

- List items

- Text fields

*Illustration: Four components shown in pressed state.*

Pressed states for:

- FAB

- Icon button

- Chip

- Segmented button

Pressed states aren’t inherited by communication, navigation, or some containment components:

- App bars

- Badges

- Bottom navigation

- Dialogs

- Menus

- Sheets

- Tabs

*Illustration: Mobile screen showing entire app bar in pressed state is an error.*

**Don’t**

The individual components that are actionable within the app bar inherit pressed states, not the whole app bar

#### Behavior

Pressed states are initiated by user keyboard or voice input on an interactive element.

*Illustration: Enabled state activated to pressed state.*

Activated states appear in user-initiated order

Pressed states can be combined with hovered, focused, activated, or selected states.

*Illustration: Hovered state activated to a pressed state.*

Activated states can be represented in combination with hover and focus

There may only be a single pressed state at a time in a layout.

*Illustration: Pressed state on one card at a time.*

A pressed state applied to one card at a time

### Dragged

A dragged state occurs when a user presses and moves an element or component. Dragged states should be low emphasis, to avoid distracting users from their task.

Dragged states use a lower emphasis overlay. It can be applied to the entire component or to elements within a component.

Some components, such as list items, chips, or cards, can inherit elevation to signify a dragged state.

*Illustration: List item shown in dragged state.*

Dragged list item

Dragged states are inherited by some containment and selection components:

- Cards

- Chips

- List items

- Sliders

*Illustration: A chip and a card both shown in dragged state.*

Dragged states for:

- Chip

- Card

Dragged states aren’t inherited by action, communication, navigation, or some containment components:

- App bars

- Badges

- Buttons

- Dialogs

- Menus

- Navigation bar, drawer, and rail

*Illustration: Mobile screen with app bar in dragged state is an error.*

**Don’t**

Components like an app bar that require consistent placement should not inherit dragged states

#### Behavior

Dragged states are initiated when users touch and hold elements, using an input method such as a tap or click.

*Illustration: Going through the states of a draggable list item: enabled, hovered, dragged.*

A list item in a dragged state

There may only be a single dragged state at a time within a layout.

*Illustration: Cursor dragging cards one at a time.*

Dragged state applied to one card at a time
