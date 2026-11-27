# Navigation drawer — Specs

[Official article](https://m3.material.io/components/navigation-drawer/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

The navigation drawer is no longer recommended in the Material 3 Expressive update. For those who have updated, use an expanded navigation rail, which has mostly the same functionality of the navigation drawer and adapts better across breakpoints.

*Illustration: Navigation drawer diagram numbering 7 elements*

- Container

- Headline

- Label text

- Active indicator

- Badge label text

- Scrim

- Icon

### Tokens & specs

The navigation drawer has one token set. Learn about design tokens

Close

### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Navigation drawer diagram numbering 9 color roles.*

Navigation drawer color roles used for light and dark schemes:

- Surface container low

- On surface variant

- On secondary container

- On secondary container

- Secondary container

- On secondary container

- On surface variant

- On surface variant

- Scrim

For divider color roles, go to divider specs.

### States

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: 4 navigation drawers illustrating enabled, hovered, focused, and pressed states.*

Navigation drawer states:

- Enabled

- Hovered

- Focused

- Pressed

State specs are in the tokens module above

### Measurements

#### Standard navigation drawer

*Illustration: Standard navigation drawer with measurements shown for various elements.*

Element size measurements

*Illustration: Standard navigation drawer with measurements shown for padding and margins.*

Padding and margins

| Attribute | Value |
| --- | --- |
| Container height | 100% |
| Container width | 360dp |
| Container shape | 0,16,16,0dp corner radii |
| Icon size | 24dp |
| Active indicator height | 56dp |
| Active indicator shape | 28dp |
| Active indicator width | 336dp |
| Horizontal label alignment | Start-aligned |
| Left padding | 28dp |
| Right padding | 28dp |
| Active indicator padding | 12dp |
| Padding between elements | 0dp |

#### Modal navigation drawer

*Illustration: Modal navigation drawer with measurements shown for various elements.*

Element size measurements

*Illustration: Modal navigation drawer with measurements shown for padding and margins.*

Padding and margins

| Attribute | Value |
| --- | --- |
| Container height | 100% |
| Container width | 360dp |
| Icon size | 24dp |
| Active indicator height | 56dp |
| Active indicator shape | 28dp |
| Active indicator width | 336dp |
| Horizontal label alignment | Start-aligned |
| Left padding | 28dp |
| Right padding | 28dp |
| Active indicator padding | 12dp |
| Padding between elements | 0dp |
