# Time pickers — Accessibility

[Official article](https://m3.material.io/components/time-pickers/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to use assistive technology to:

- Select or enter hours, minutes, seconds, or milliseconds

- Choose between 12-hour or 24-hour clock format

- Enter time selection directly using input fields

### Interaction & style

Material requires time pickers to allow direct time entry through text input in addition to the scroll and dial selector. This toggle is built into the component by default.

Allowing text input makes it easier for those using keyboard   inputs  Device inputs provide interactive control of an app. Common inputs include a mouse, keyboard, and touchpad.   More on inputs   rather than touch screens.

*Illustration: Time picker with active manual text input for hours.*

Text input is available for both dial and scroll time pickers

#### Targets

Targets for a scroll field’s inactive values need to be at least 48dp high.

The tap targets for the AM/PM button and input toggle need to be at least 48x48dp.

*Illustration: Diagram showing scroll fields' target sizes.*

Scroll fields, whether active or inactive, must be at least 48dp high

Targets for each dial item need to be at least 48x48dp.

*Illustration: Dial time picker selector specs, selecting hour 7.*

Dial targets should be a minimum of 48x48dp

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Focus lands on (non-disabled) time slot, and moves to the next element |
| Shift + Tab | Focus moves to the previous element |
| Arrow keys | Focus moves between hours or minutes, once hour or minute field is selected. When AM/PM radio group is focused, selection moves between AM and PM. Up / down moves to previous / next option in scroll field. |
| Space or Enter | Activates the (non-disabled) time slot or button. Allows direct entry of numbers in input. Confirms hour and minute for dial, input, and scroll. |

### Labeling elements

The hour and minute fields have different roles depending on the type of time picker.

*Illustration: Accessibility tag on a dial time picker's hour field lists “Toggle” for the element.*

On dial time pickers, the fields are toggles, not directly editable text fields

*Illustration: Accessibility tag on an input time picker's hour field lists “Text input” for role.*

On input time pickers, the fields are text inputs

*Illustration: Accessibility tag on a scroll time picker's hour field lists “Rotor” for element.*

On scroll time pickers, the fields are rotors

The AM/PM buttons use a radio group role, as only one can be selected at a time.

*Illustration: Accessibility tag on the AM button lists “Label: AM, Role: Button.”*

The AM/PM buttons are radio group. Selecting one unselects the other.

Each hour on the dial input is listed out of 12 for a 12-hour dial. Minutes are listed out of 60. Examples:

- “Hour 7 of 12”

- “Hour 23”

- “Minute 24 of 60”

*Illustration: Accessibility tag on the time picker's dial selector lists "Hour 7 of 12.”*

The label on a dial time picker shows the hour out of 12, on a 12-hour dial

| Element | Accessibility label | Role (Wiz and Jetpack Compose) | Role (Android Views) |
| --- | --- | --- | --- |
| Hour input | Hour | Text input | Text input |
| Hour scroll | Hour | Rotor (element) | Rotor (element) |
| Hour dial | Hour | Toggle (element) | Toggle (element) |
| Minute input | Minute | Text input | Text input |
| Minute dial | Minute | Rotor (element) | Rotor (element) |
| Minute toggle | Minute | Toggle (element) | Toggle (element) |
| AM/PM selection | AM PM | Radio group | Radio group |
| Picker toggle button | Toggle input picker Toggle dial picker Toggle scroll picker | Button | Button |
| Cancel button | Cancel | Button | Button |
| OK button | OK | Button | Button |
| Clock dial time selection | 12-hour: Hour {Value} of 12 24-hour: Hour {Value} Minutes: Minute {Value} of 60 | Button | Button |

### Navigation

#### Initial focus

Initial focus lands on the hour field.

*Illustration: Dial time picker with hour in focus.*

The hour field is focused first

#### Dial navigation

Tab to move through the hour, minute, and AM/PM options. Use arrow keys to toggle between AM and PM, and Enter to select.

Enter on the hour or minute field will allow selection of specific numbers. Once focus moves to the dial, it begins on minute 0 or hour 12. Right or Down will move through hours or minutes clockwise. Left or Up will move counter-clockwise.

Selecting Enter will confirm hour or minute.

*Illustration: A dial time picker with Tab and Left key moving the dial selector clockwise.*

Right or Down moves the dial clockwise. Left or Up moves the dial counter-clockwise.
