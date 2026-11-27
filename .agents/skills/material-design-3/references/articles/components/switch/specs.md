# Switch — Specs

[Official article](https://m3.material.io/components/switch/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: 3 elements of a switch.*

- Track

- Handle (formerly "thumb")

- Icon

### Tokens & specs

Browse the component elements, attributes, tokens, and their values. Learn more about design tokens

Close

### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: 6 color roles of a switch in light and dark themes.*

Switch color roles used for light and dark themes:

- Surface container highest

- Outline

- Outline

- Primary

- On primary

- On primary container

#### Adjacent text label color

Use the   color role  Color roles are assigned to UI elements based on emphasis, container type, and relationship with other elements. This ensures proper contrast and usage in any color scheme.   More on color roles   on surface for adjacent text labels. This remains the same even if interacting with the label or component.

*Illustration: The large body text adjacent to switches uses "on surface" color and the body text uses "on surface variant."*

The text label uses on surface. Supporting text may use on surface variant.

### States

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: 5 states of a switch shown in light and dark themes.*

- Enabled

- Hovered

- Focused

- Pressed

- Disabled

State specs are in the token module above

### Measurements

*Illustration: Measurements of switches without icons.*

Switches without icons

*Illustration: Measurements of pressed switches without icons.*

Pressed switches without icons

*Illustration: Measurements of switches with icons.*

Switches with icons

*Illustration: Measurements of pressed switches with icons.*

Pressed switches with icons

| Element | Attribute | Value |
| --- | --- | --- |
| Track | Height | 32dp |
| Width | 52dp |  |
| Outline width | 2dp |  |
| Shape | md.sys.shape.corner.full |  |
| Handle | Height (unselected) | 16dp |
| Height - with icon | 24dp |  |
| Height (selected) | 24dp |  |
| Height (pressed) | 28dp |  |
| Width (unselected) | 16dp |  |
| Width - with icon | 24dp |  |
| Width (selected) | 24dp |  |
| Width (pressed) | 28dp |  |
| Shape | md.sys.shape.corner.full |  |
| State layer | Size | 40dp |
| Shape | md.sys.shape.corner.full |  |
| Target | Size | 48dp |
| Icon | Size (selected) | 16dp |
| Icon | Size (unselected) | 16dp |

### Configurations

- Without icons

- Icon on selected switch

- Icon on selected and unselected switch

*Illustration: 3 example switches with and without icons in on and off states.*
