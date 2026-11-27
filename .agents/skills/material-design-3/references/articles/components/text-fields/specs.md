# Text fields — Specs

[Official article](https://m3.material.io/components/text-fields/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Tokens & specs

Browse the component elements, attributes, tokens, and their values. Learn about design tokens

Close

### Filled text field

*Illustration: Diagram of a filled text field indicating the 10 parts of its anatomy.*

- Container

- Leading icon (optional)

- Label text in empty field

- Label text in populated field

- Trailing icon (optional)

- Focused active Indicator

- Caret

- Input text

- Supporting text (optional)

- Enabled active indicator

#### Filled text field color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Diagram of a filled text field indicating its color mappings.*

Filled text field color roles used for light and dark schemes:

- Surface container highest

- On surface variant

- On surface variant

- Primary

- On surface variant

- Primary

- Primary

- On surface

- On surface variant

- On surface

#### Filled text field states

States are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: Side by side view of empty and populated filled text fields across different states, showing the differences between enabled, focused, hovered, and disabled.*

- Enabled (empty)

- Focused (empty)

- Hovered (empty)

- Disabled (empty)

- Enabled (populated)

- Focused (populated)

- Hovered (populated)

- Disabled (populated)

#### Filled text field error states

Error   states  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. An error message can display instructions on how to fix it. Error messages are displayed below the text field as supporting text until fixed.

*Illustration: Side by side view of empty and populated filled text fields across different error states, showing the differences between enabled, focused, hovered.*

- Enabled (empty)

- Focused (empty)

- Hovered (empty)

- Enabled (populated)

- Focused (populated)

- Hovered (populated)

#### Filled text field measurements

*Illustration: Diagram showing layout values and paddings for filled text fields without icons.*

Padding and size measurements without icons

*Illustration: Diagram showing layout values and paddings for outlined text fields with leading and trailing icons.*

Padding and size measurements with icons

*Illustration: A diagram showing layout values and paddings for supporting text, and supporting text in combination with a character count.*

Padding and size measurements with supporting text and character count

| Attribute | Value |
| --- | --- |
| Default container height | 56dp |
| Label alignment (unpopulated) | Vertically centered |
| Top/bottom padding | 8dp |
| Left/right padding without icons | 16dp |
| Left/right padding with icons | 12dp |
| Icon alignment | Vertically centered |
| Padding between icons and text | 16dp |
| Supporting text and character counter top padding | 4dp |
| Padding between supporting text and character counter | 16dp |
| Target size | 56dp |

#### Filled text field configurations

*Illustration: Side by side view of filled text fields in different configurations.*

Empty and populated filled text fields with:

- Supporting text

- Trailing icon

- Leading icon

- Leading and trailing icons

- Prefix

- Suffix

- Multi-line text field

### Outlined text field

*Illustration: Diagram of an outlined text field indicating the 9 parts of its anatomy*

- Enabled container outline

- Leading icon (optional)

- Label text in empty field

- Label text in populated field

- Trailing icon (optional)

- Focused container outline

- Caret

- Input text

- Supporting text (optional)

#### Outlined text field color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Diagram of an outlined text field indicating its color mappings*

Outlined text field color roles used for light and dark schemes:

- Outline

- On surface variant

- On surface variant

- Primary

- On surface variant

- Primary

- Primary

- On surface

- On surface variant

#### Outlined text field states

States are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: Side by side view of empty and populated outlined text fields across different states, showing the differences between enabled, focused, hovered, and disabled.*

- Enabled (empty)

- Focused (empty)

- Hovered (empty)

- Disabled (empty)

- Enabled (populated)

- Focused (populated)

- Hovered (populated)

- Disabled (populated)

#### Outlined text field error states

Error   states  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. An error message can display instructions on how to fix it. Error messages are displayed below the text field as supporting text until fixed.

*Illustration: Side by side view of empty and populated filled text fields across different error states, showing the differences between enabled, focused, hovered.*

- Enabled (empty)

- Focused (empty)

- Hovered (empty)

- Enabled (populated)

- Focused (populated)

- Hovered (populated)

#### Outlined text field measurements

*Illustration: A diagram showing layout values and paddings for outlined text fields without icons.*

Padding and size measurements without icons

*Illustration: A diagram showing layout values and paddings for outlined text fields with leading and trailing icons.*

Padding and size measurements with icons

*Illustration: A diagram showing layout values and paddings for supporting text, and supporting text in combination with a character count.*

Padding and size measurements with supporting text and character count

| Attribute | Value |
| --- | --- |
| Container height | 56dp |
| Left/right padding without icons | 16dp |
| Left/right padding with icons | 12dp |
| Padding between icons and text | 16dp |
| Icon alignment | Vertically centered |
| Supporting text and character counter top padding | 4dp |
| Padding between supporting text and character counter | 16dp |
| Label alignment | Vertically centered |
| Left/right padding populated label text | 4dp |
| Target size | 56dp |

#### Outlined text field configurations

*Illustration: A side by side view of outlined text fields in different configurations.*

Empty and populated outlined text fields with:

- Supporting text

- Trailing icon

- Leading icon

- Leading and trailing icons

- Prefix

- Suffix

- Multi-line text field
