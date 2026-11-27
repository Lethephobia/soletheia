# Bottom sheets — Accessibility

[Official article](https://m3.material.io/components/bottom-sheets/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

Users should be able to:

- Resize bottom sheets without having to rely on touch gestures

### Interaction & style

#### Touch target area

The top 48dp portion of the bottom sheet is interactive when user-initiated resizing is available and the drag handle is present.

*Illustration: Touch target area of a bottom sheet.*

To ensure touch target accessibility, the top portion of a bottom sheet can be reserved for resize interactions

#### Initial focus

The optional drag handle can be   focused  A focused state communicates when a user has highlighted an element, using an input method such as a keyboard or voice.   More on focused state   in the tab order and interacted with using non-touch   inputs  Inputs are devices that provide interactive control of an app. Common inputs are a mouse, keyboard, and touchpad.  , such as keyboard or   switch  Switches toggle the state of an item on or off.   More on switches   controls.

*Illustration: Focus on the drag handle of a bottom sheet.*

Visible focus shown on the drag handle affordance

#### Dragging

Include a single-pointer alternative for any action that can be completed by dragging.

Drag handles should cycle the bottom sheet through available heights when selected. If a drag handle can’t be used, add a button to do this action.

*Illustration: Bottom sheet with focused drag handle at lower preset height.*

Interacting with the drag handle can quickly move a bottom sheet through preset heights

*Illustration: Bottom sheet with drag handle at higher preset height.*

A bottom sheet can automatically resize to another height after interacting with the drag handle

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Focus lands on drag handle |
| Space / Enter | Toggles between available heights |

### Labeling

Label only the drag handle. The   accessibility  Accessible design makes products usable for people with all kinds of abilities.   More on accessibility   role for the drag handle is “button.”

*Illustration: Labeled drag handle with role of button.*

Label the drag handle
