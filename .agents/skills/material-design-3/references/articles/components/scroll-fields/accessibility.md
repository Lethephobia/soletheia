# Scroll fields — Accessibility

[Official article](https://m3.material.io/components/scroll-fields/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to use assistive technology to:

- Select or enter values and units of measurement

- Enter measurement selection manually using input fields

### Interaction & style

#### Include both swipe & text input options

Any scroll field needs a way to also input text with a keyboard, like a   toggle button  Toggle buttons can be selected and unselected.   More on icon buttons   next to the scroll fields, or a separate   text field  Text fields let users enter text into a UI.   More on text fields  .

Material's   scroll time picker  The scroll time picker is a compact way to select time.   More on time pickers   has a built-in button that toggles to an   input time picker  Input time pickers allow people to set a time using a keyboard. This option is accessible from any mobile time picker interface via the keyboard icon.   More on time pickers  . Consider using a similar pattern.

*Illustration: The keyboard toggle on a scroll field activates input mode and allows direct entry of liters.*

Scroll fields are always paired with an input toggle in time pickers to allow text input

#### Targets

Targets for inactive values need to maintain a minimum height of 48dp, which stretches outside the container by default.

*Illustration: Diagram showing scroll field’s tap targets.*

All inactive values present should have a minimum 48dp height

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Focus lands on scroll field |
| Space or Enter | Activates the scroll field |
| Up / Down | Selects option above or below in scroll field’s list |
