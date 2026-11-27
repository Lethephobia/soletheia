# Scroll fields — Specs

[Official article](https://m3.material.io/components/scroll-fields/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Tokens & specs

Select a component variant below to see its elements, attributes, tokens, and their values. Learn more about design tokens

Close

### Anatomy

*Illustration: Diagram identifying the 6 elements of a scroll field.*

- Scroll field container

- Inactive number

- Active number

- Selected scroll field container

- Selected active number

- Cursor

### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Side-by-side light and dark diagrams indicating the 6 different color elements of a scroll field.*

Scroll field color roles used for light and dark themes:

- Surface container lowest

- Outline

- On surface

- Primary

- Primary

- Primary

### States

*Illustration: Side-by-side light and dark diagram showing the 8 interactive states of scroll fields.*

- Enabled (inactive)

- Hovered (inactive)

- Focused (inactive)

- Disabled (inactive)

- Enabled (active)

- Hovered (active)

- Focused (active)

- Disabled (active)

### Measurements

Scroll fields hug the contents by default, down to a minimum width and height per size. In larger windows, the fields can fill the container instead, or have a custom fixed size.

*Illustration: Diagram of width and height measurements for scroll fields, by number of digits.*

- Small (1-2 digits)

- Medium (3 digits)

- Large (4 digits)

### High contrast

High contrast mode is an accessibility feature that aims to maximize legibility by using a limited color palette, like black and white. Learn more about high contrast

*Illustration: Two fields, one with scroll and one with direct input, using high-contrast mode.*

Scroll field in high-contrast mode
