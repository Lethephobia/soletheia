# Date pickers — Specs

[Official article](https://m3.material.io/components/date-pickers/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Tokens & specs

Select a component variant below to see its elements, attributes,   tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  , and their values.

Close

### Docked date picker

*Illustration: Diagram indicating the 11 elements of a docked date picker.*

- Outlined text field

- Menu button: Month selection

- Menu button: Year selection

- Icon button

- Weekdays label text

- Unselected date

- Today’s date

- Outside month date

- Text buttons

- Selected date

- Container

*Illustration: Diagram indicating 8 elements of a docked date picker with an open dropdown menu showing the months May to November.*

- Outlined text field

- Menu button: Month selection (pressed)

- Menu button: Year selection (disabled)

- Header

- Menu

- Selected list item

- Unselected menu list item

- Container

#### Docked date picker color

Color values are implemented through design tokens. For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: 11 color roles of a docked date picker in light and dark themes.*

Docked date picker color roles used for light and dark themes:

- Primary

- On surface variant

- On surface variant

- On surface

- On surface

- Primary

- On surface variant

- Primary

- Surface container high

- Primary

- On primary

*Illustration: 7 color roles of a docked date picker menu in light and dark themes.*

Docked date picker menu color roles used for light and dark themes:

- Primary

- On surface variant

- On surface

- Outline variant

- Surface container high

- Surface variant

- On surface

#### Docked date picker measurements

*Illustration: Diagram of padding, size, and layout measurements.*

Docked date picker padding and size measurements

*Illustration: Diagram of padding, size, and layout measurements.*

Docked date picker month menu padding and size measurements

#### Docked date picker configurations

*Illustration: 3 configurations of docked date picker.*

- Day selection

- Month selection

- Year selection

### Modal date picker

*Illustration: Diagram indicating the 13 elements of a modal date picker in the day selection view.*

- Headline

- Supporting text

- Header

- Container

- Icon button

- Icon buttons

- Weekdays

- Today’s date

- Unselected date

- Text buttons

- Selected date

- Menu button

- Divider

*Illustration: 10 elements of a modal date picker menu.*

- Headline

- Supporting text

- Header

- Container

- Icon button

- Unselected year

- Selected year

- Text buttons

- Divider

- Menu button

*Illustration: Diagram indicating the 15 elements of a modal date picker when selecting a range of dates.*

- Headline

- Supporting text

- Icon button

- Header

- Text button

- Icon button

- Weekdays label text

- Container

- Today’s date

- Unselected date

- In-range active indicator

- In-range date

- Month subhead

- Selected date

- Divider

#### Modal date picker color

Color values are implemented through design tokens. For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: 12 color roles of a modal date picker day selection view.*

Modal date picker color roles used for light and dark themes in a day selection menu:

- On surface

- On surface variant

- Surface container high

- On surface variant

- On surface variant

- On surface

- Primary

- On surface

- Primary

- Primary

- On surface variant

- Outline variant

*Illustration: Diagram of 9 color roles of a modal date picker year selection view.*

Modal date picker color roles used for light and dark themes in a year selection menu:

- On surface

- On surface variant

- Surface container high

- On surface variant

- On surface variant

- Primary

- Primary

- Outline variant

- On surface variant

*Illustration: Diagram of 14 color roles of a modal date picker when selecting a range of dates.*

Modal date picker range selector color roles used for light and dark themes:

- On surface

- On surface variant

- On surface variant

- Surface container high

- Primary

- On surface variant

- On surface

- Primary

- On surface

- Secondary container

- On secondary container

- Outline variant

- On surface variant

- Primary

#### Modal date picker measurements

*Illustration: Diagram of size and padding measurements in day selection view.*

Modal date picker padding and size measurements

*Illustration: Diagram of size and padding measurements in year selection view.*

Modal date picker year selector padding and size measurements

*Illustration: Diagram of size and padding measurements when selecting a range of dates.*

Modal date picker date range selector padding and size measurements

#### Modal date picker configurations

*Illustration: 3 configurations of a modal date picker shown in dark mode.*

- Single date selection

- Date range selection

- Year selection

### Modal date input

*Illustration: Diagram indicating the 8 elements of a modal date input.*

- Headline

- Supporting text

- Header

- Container

- Icon button

- Outlined text field

- Text buttons

- Divider

#### Modal date input color

Color values are implemented through design tokens. For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Diagram indicating the 7 color roles of a modal date input.*

Modal date input color roles used for light and dark themes:

- On surface

- On surface variant

- Surface container high

- On surface variant

- Primary

- Primary

- Outline variant

#### Modal date input measurements

*Illustration: Diagram of the padding and size measurements of a modal date input.*

Modal date input padding and size measurements

#### Modal date input configurations

*Illustration: 2 configurations of modal date input.*

- Single date input

- Date range input

### Element states

*Illustration: Diagram of 5 various states for date and year elements within date pickers.*

States for date and year selection:

- Default (enabled)

- Disabled

- Hovered

- Focused

- Pressed (ripple)
