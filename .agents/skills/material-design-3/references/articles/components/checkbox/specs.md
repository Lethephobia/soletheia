# Checkbox — Specs

[Official article](https://m3.material.io/components/checkbox/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Tokens & specs

Browse the component elements, attributes, tokens, and their values.

Close

### Checkbox

*Illustration: Diagram of checkbox indicating the 2 parts of its anatomy.*

- Container

- Icon

### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Checkbox color roles in light and dark themes.*

- Checkbox

- State-layer

- Icon

#### Adjacent text label color

Use the   color role  Color roles are assigned to UI elements based on emphasis, container type, and relationship with other elements. This ensures proper contrast and usage in any color scheme.   on surface for adjacent text labels. This remains the same even if interacting with the label or component.

*Illustration: Checkboxes with text labels. The text color is the same for checked and unchecked checkboxes.*

The text color remains the same regardless if the checkbox is selected or not

### States

States are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: Side by side view of states in light and dark themes.*

- Enabled

- Disabled

- Hovered

- Focused

- Pressed

### Measurements

*Illustration: Diagram of a selected checkbox with a container width and height of 18dp and a state-layer width and height of 40dp.*

| Attribute | Value |
| --- | --- |
| Container size | 18dp |
| Container corner shape | 2dp |
| Icon size | 18dp |
| Icon alignment | Center-aligned |
| Target size | 48dp |
| State-layer size | 40dp |
