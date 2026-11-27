# Time pickers — Overview

[Official article](https://m3.material.io/components/time-pickers/overview) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

- Time pickers can be placed on a page, embedded directly within lists Lists are continuous, vertical indexes of text and images. More on lists and sheets, or presented as modals

- Use scroll pickers inline, dial pickers in a modal, and have an option to swap these to input pickers for text input

- Can adapt to 12-hour and 24-hour time, horizontal or vertical orientations

- Only use for selecting hours and minutes

- Make sure time can easily be selected on a mobile device

*Illustration: A scroll time picker, with the ability to select day of the week, next to a 12-hour dial time picker.*

Time selection can be paired with day of the week and accessed through multiple inputs

### Availability & resources

Close

### M3 Expressive update

The expressive update added the scroll time picker variant, updated shapes, and updated color styling to all variants. More on M3 Expressive

star

Note:

In Jetpack Compose, the Expressive styling is called "vibrant"

Oct 2026

Variants and naming

- Added scroll time picker

- Updated input time picker and dial time picker with expressive styles

Expressive styles

- Higher contrast on hour and minute fields, and dial selector

- Expressive button shape, color, and behavior for AM and PM buttons

- Removed select time label

*Illustration: Expressive variants for time picker: scroll, input, and dial.*

The expressive update added scroll time pickers, and updated input and dial time pickers

### Differences from M2 to M3 baseline

- Color: New color mappings and compatibility with dynamic color Dynamic color takes a single color from a user's wallpaper or in-app content and creates an accessible color scheme assigned to elements in the UI. More on dynamic color

*Illustration: Time picker’s old color mappings. The selected hour of 7 and AM text is purple, on a purple background.*

M2: Time pickers had different color mappings

*Illustration: Time picker's new color mappings. The selected hour of 7 and AM text is black, with different background colors.*

M3: Time pickers have new color mappings compatible with dynamic color
