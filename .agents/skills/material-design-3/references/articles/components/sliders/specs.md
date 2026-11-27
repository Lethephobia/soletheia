# Sliders — Specs

[Official article](https://m3.material.io/components/sliders/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Variants

*Illustration: 3 variants of sliders.*

- Standard

- Centered

- Range

| Variant | M3 | M3 Expressive |
| --- | --- | --- |
| Standard | Available as “continuous” slider | Available |
| Centered | Available (web only) | Available |
| Range | Available | Available |
| Discrete | Available | Available as “stops” configuration |

### Configurations

*Illustration: Orientation and size configurations of sliders.*

- Orientation: Horizontal, vertical

- Size: XS, S, M, L, XL

*Illustration: Optional anatomy configurations of sliders.*

- Inset icon

- Stops

- Value indicator

| Category | Configuration | M3 | M3 Expressive |
| --- | --- | --- | --- |
| Inset icon | No (default) | Available | Available |
| Yes | -- | Available |  |
| Orientation | Horizontal (default) | Available | Available |
| Vertical | -- | Available |  |
| Size | XS (default) | Available | Available |
| S, M, L, XL | -- | Available on Android Views (MDC-Android). Available as tokens on other platforms.* |  |
| Stop indicators | No (default), Yes | Available as “discrete” slider | Available |
| Value Indicator | No (default), Yes | Available | Available |

*Configurations only available using tokens don’t have implemented presets in code. To change the size, swap the default size tokens md.comp.slider.xsmall.[...] with those of the desired size.

### Tokens & specs

Slider tokens are organized into a common token set, and token sets for each size. Switch token sets from the table’s menu. Learn more about design tokens

Close

### Anatomy

*Illustration: 6 elements of a slider.*

- Value indicator (optional)

- Stop indicators (optional)

- Active track

- Handle

- Inactive track

- Inset icon (optional)

### Color

*Illustration: 9 color roles of a slider.*

Slider color roles used for light and dark schemes:

- Inverse surface

- Inverse on surface

- Primary

- On primary

- Primary

- Secondary container

- On secondary container

- On secondary container

- On primary

### States

*Illustration: 5 states of sliders in light and dark schemes.*

- Enabled

- Disabled

- Hovered

- Focused

- Pressed

### Measurements

*Illustration: Common slider padding and size measurements.*

Padding and size measurements for common sliders

*Illustration: Slider padding and size measurements at each size configuration, XS to XL.*

Padding and size measurements for XS, S, M, L, and XL sliders

| Attribute | XS | S | M | L | XL |
| --- | --- | --- | --- | --- | --- |
| Track height | 16dp | 24dp | 40dp | 56dp | 96dp |
| Label container height | 44dp |  |  |  |  |
| Label container width | 48dp |  |  |  |  |
| Handle height | 44dp | 44dp | 52dp | 68dp | 108dp |
| Handle width | 4dp |  |  |  |  |
| Track shape | 8dp | 8dp | 12dp | 16dp | 28dp |
| Inset icon size | -- | -- | 24dp | 24dp | 32dp |
