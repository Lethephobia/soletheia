# Radio button — Specs

[Official article](https://m3.material.io/components/radio-button/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Diagram of enabled radio button.*

- Radio button icon

### Tokens & specs

Learn more about design tokens

Close

### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Diagram of selected and unselected radio button colors.*

Radio button color roles used for light and dark themes:

- Primary

- On surface variant

#### Adjacent text label color

Use the   color role  Color roles are assigned to UI elements based on emphasis, container type, and relationship with other elements. This ensures proper contrast and usage in any color scheme.   on surface for adjacent text labels. This remains the same even if interacting with the label or component.

*Illustration: Radio buttons with labels. The labels are the same color for both selected and unselected radio buttons.*

The text color remains the same regardless if the button is selected or not

### States

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: Diagram of radio button states including enabled, hover, focus, pressed, and disabled.*

- Enabled

- Hover

- Focus

- Pressed

- Disabled

State specs are in the token module above

### Measurements

*Illustration: Diagram of radio button layout values.*

Radio button size measurements

| Attribute | Value |
| --- | --- |
| Icon size | 20dp |
| State layer size | 40dp |
| Target size | 48dp |
