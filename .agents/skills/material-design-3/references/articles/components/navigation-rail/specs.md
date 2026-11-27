# Navigation rail — Specs

[Official article](https://m3.material.io/components/navigation-rail/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Variants

*Illustration: 2 variants of navigation rails.*

- Collapsed navigation rail

- Expanded navigation rail

#### Baseline variants

The baseline navigation rail is no longer recommended, and should be replaced by the collapsed navigation rail. View baseline tokens

*Illustration: Baseline navigation rail.*

- The baseline navigation rail is no longer recommended

| Variant | M3 | M3 Expressive |
| --- | --- | --- |
| Collapsed navigation rail | -- | Available |
| Expanded navigation rail | -- | Available |
| Navigation rail (baseline) | Available | Not recommended. Use collapsed navigation rail. |

### Configurations

*Illustration: Standard and modal layouts of navigation rail.*

- Expanded layout: standard

- Expanded layout: modal

| Category | Configuration | M3 | M3 Expressive |
| --- | --- | --- | --- |
| Expanded layout | Standard (default) | Available as navigation drawer | Available |
| Modal | Available as navigation drawer | Available |  |
| Expanded behavior | Hide when collapsed | -- | Available |

### Tokens & specs

Browse the component elements, attributes, tokens, and their values. Learn about design tokens

Close

### Anatomy

*Illustration: 9 elements of collapsed and expanded navigation rails.*

Collapsed and expanded navigation rail elements:

- Container

- Menu (optional)

- FAB or Extended FAB (optional)

- Icon

- Active indicator

- Label text

- Large badge (optional)

- Large badge label (optional)

- Small badge (optional)

### Color

Color values are implemented through design tokens. For designers, this means working with color values that correspond with tokens; in implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Color roles of 9 elements of collapsed and expanded navigation rails in light and dark color schemes.*

Navigation rail color roles used for light and dark schemes:

- Surface container (optional)

- On secondary container

- Secondary container

- Secondary (vertical), On secondary container (horizontal)

- On surface variant

- On surface variant

- Error

- On error

- Error

### States

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or an interactive element.

The navigation item’s target area always spans the full width of the nav rail, even if the item container hugs its contents.

*Illustration: 4 states of collapsed navigation rails.*

*Illustration: 4 states of expanded navigation rails.*

- Enabled

- Hovered

- Focused

- Pressed

### Measurements

*Illustration: Padding and measurements for expanded and collapsed navigation rails.*

Navigation rail padding and size measurements

### Common layouts

*Illustration: 4 common layouts of collapsed navigation rail.*

*Illustration: 4 common layouts of expanded navigation rail.*

- Three navigation items

- Three navigation items with a menu

- Three navigation items with a FAB

- Three navigation items with a menu and FAB

### Baseline navigation rail

*Illustration: 8 elements of baseline navigation rail.*

- Container

- Menu icon (optional)

- Icon

- Active indicator

- Label text

- Large badge label (optional)

- Large badge (optional)

- Badge (optional)

#### Tokens & specs

Close

#### Color

Color values are implemented through design tokens. For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: 8 color roles of baseline navigation rail.*

Navigation rail color roles used for light and dark themes:

- On secondary container

- Secondary container

- On surface

- On surface variant

- On surface variant

- Error

- On error

- Error

#### States

States are visual representations used to communicate the status of a component or interactive element.

*Illustration: 8 states of baseline navigation rail.*

Navigation rail states:

- Enabled (on active destination)

- Hovered (on active destination)

- Focused (on active destination)

- Pressed (on active destination)

- Enabled (on inactive destination)

- Hovered (on inactive destination)

- Focused (on inactive destination)

- Pressed (on inactive destination)

#### Measurements

*Illustration: Baseline nav rail size measurements.*

Navigation rail size measurements

*Illustration: Baseline nav rail padding and margin measurements.*

Navigation rail padding and margin measurements

#### Configurations

Common arrangements of elements within a navigation rail.

*Illustration: 5 configurations of the baseline navigation rail.*

- With a menu

- With a FAB

- With menu and FAB, without labels

- All destinations with text labels

- With menu, FAB, and label text for all destinations
