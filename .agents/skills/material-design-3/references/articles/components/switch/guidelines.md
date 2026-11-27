# Switch — Guidelines

[Official article](https://m3.material.io/components/switch/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: A switch in 2 states, off and on.*

Switches change settings and other options immediately

### Usage

Switches are best used to adjust settings and other standalone options.

They make a binary   selection  Selection lets users choose specific items to act on.   More on selection  :

- On and off

- True and false

The effects of a switch should start immediately, without needing to save.

*Illustration: Toggling a switch turns on dark mode in Settings on a mobile device.*

Use a switch to turn an option on and off

Use switches to:

- Toggle a single item on or off

- Immediately activate or deactivate something

*Illustration: Switch used in notification settings to turn on and off the "play over notifications" function.*

Switches are commonly used on mobile to turn settings on or off

Switches control binary options, not opposing ones. A binary option represents a single   selection  Selection lets users choose specific items to act on.   More on selection   that's either on or off.

Opposing options are when only one option in a set can be selected at a time, like a   list  Lists are continuous, vertical indexes of text and images.   More on lists   or map view. Use a   connected button group  Connected button groups have smaller inner corners and are best used for selection.   More on button groups   instead.

*Illustration: A connected button group with options of List View and Map View.*

**Do**

Use a connected button group to choose between opposing options

*Illustration: A switch with non-binary options of List View and Map View.*

**Don’t**

Avoid using switches to toggle between opposing options

#### Alternate selection controls

Checkboxes  Checkboxes let users select one or more items from a list, or turn an item on or off.   More on checkboxes  ,   radio buttons  Radio buttons let people select one option from a set of options.   More on radio buttons  , and switches are the three main kinds of selection controls. They help people make choices, like selecting options or turning settings on and off.

Use checkboxes to select multiple related options in a list.

Use radio buttons to select a single option in a list.

Use switches to select standalone or more verbose options in a list, like settings.

*Illustration: 2 checkboxes, 1 unchecked and 1 checked.*

Checkboxes

*Illustration: 2 radio buttons, 1 in an enabled state, 1 in a disabled state.*

Radio buttons

*Illustration: Mobile screen with checkboxes to select list items and call to action button to update the list.*

**Do**

Use checkboxes (not switches) to let people select one or more options from a list

*Illustration: Mobile screen with checkboxes to select list items and call to action switch to update the list.*

**Don’t**

A switch can't replace a button. People expect a call to action to be a button, not a switch.

*Illustration: Radio buttons used to select a language for a mobile app.*

**Do**

Use radio buttons (not switches) when only one item can be selected from a list

*Illustration: Mobile screen with switches to select list items and call to action button to update the list.*

**Don’t**

Avoid using a switch to select multiple options that require people to save. Switches should be immediate. Use checkboxes instead.

### Anatomy

*Illustration: 3 elements of a switch.*

- Track

- Handle

- Icon (optional)

#### Icon (optional)

The switch handle can contain an optional icon.

*Illustration: A checkmark appears on the filled circle of a handle when the switch is toggled on.*

The icon within the handle should always communicate the switch's selection

Icons can be used to visually emphasize the switch’s   selection  Selection lets users choose specific items to act on.   More on selection  . The icon’s meaning should be clear and unambiguous to help the people understand whether switch is on or off.

*Illustration: 2 switches, the unselected state icon is an X, and the selected state is a checkmark.*

**Do**

Use icons that clearly communicate whether the switch is on or off, such as an X and a checkmark

*Illustration: A switch’s unselected handle icon is a moon and the selected state icon is a pencil.*

**Don’t**

Avoid using more ambiguous or non-binary icons, such as a moon or edit icon

#### Label text

Switches should always be paired with an inline label describing what the switch controls when selected.

*Illustration: Switch label text: 1. Permission manager, App has access to your data. 2. Camera access, app has access to your camera. 3. Show password.*

**Do**

Keep labels short and direct. A label should describe what the control does when the switch is on.

*Illustration: On a mobile screen’s privacy settings, 2 switches have “On” label text and checkmark icons. The last switch has “Off” label text and no icon.*

**Don’t**

Don't add label text into the switch; the font size would be too small to be accessible. Use an appropriate icon instead.

### Placement

Switches are often arranged in stacked   layouts  Layout is the visual arrangement of elements on the screen.   More on layout  .

*Illustration: Screen showing labels and stacked switches in varying on/off modes.*

Settings screens are common places to use switches

### Behavior

A switch is successfully toggled when the handle slides to the other side of the track after an interaction.

*Illustration: A switch is toggled to turn on airplane mode and Wi-Fi switch automatically turns off.*

When selected, the switch handle slides to the opposite end of the track

When a person toggles a switch, its handle size changes and the corresponding action takes effect immediately.

*Illustration: When selected the switch’s handle gets larger and a checkmark appears on the filled circle.*

The on state of the switch is indicated by a larger handle size
