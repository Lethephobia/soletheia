# FABs — Specs

[Official article](https://m3.material.io/components/floating-action-button/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Variants

*Illustration: An icon on the container of a FAB, medium FAB, and large FAB.*

- FAB

- Medium FAB

- Large FAB

#### Baseline variants

The small FAB is still available, but no longer recommended. Jump to baseline specs

*Illustration: An icon on the container of a small FAB.*

1. Small FAB

| Variant | M3 | M3 Expressive |
| --- | --- | --- |
| FAB | Available | Available |
| Medium FAB | -- | Available |
| Large FAB | Available | Available |
| Small FAB | Available | Not recommended. Use a larger size. |

### Configurations

In the expressive update, the primary, secondary, and tertiary set colors were renamed to primary container, secondary container, and tertiary container to match the actual color roles used. New primary, secondary, and tertiary color styles were created to match the corresponding color roles. View details in the color styles section

| Category | Configuration | M3 | M3 Expressive |
| --- | --- | --- | --- |
| Color | Primary container, secondary container, tertiary container | Available as primary, secondary, tertiary | Available |
| Primary. secondary, tertiary | -- | Available |  |

### Tokens & specs

Use the table's menu to select a token set. FAB tokens are organized by size and color. Learn more about design tokens

Close

### Anatomy

*Illustration: 2 elements of the FAB.*

1. Container

2. Icon

### Color

Color values are implemented through design tokens. For design, this means working with color values that correspond with tokens. In implementation, a color value will be a token that references a value. Learn more about design tokens

#### Color styles

FABs can use several combinations of color and on-color styles, such as primary and on-primary. The following color mappings provide the same legibility and functionality, so the color mapping you use depends on style alone.

*Illustration: 6 FAB color styles in light and dark themes. Each style has 2 color roles, 1 for the container and icon.*

- Primary container & On primary container (default)

- Secondary container & On secondary container

- Tertiary container & On tertiary container

- Primary & On primary

- Secondary & On secondary

- Tertiary & On tertiary

#### Baseline color styles

Surface FAB color styles are still available, but no longer recommended.

*Illustration: Baseline FAB style in all 3 sizes.*

- Surface FABs

### States

States are visual representations used to communicate the status of a component or interactive element.

When using a non-default color mapping for FABs, make sure the state layer color is the same as the icon color. For example, the state layer color for the primary color style should be md.sys.color.primary.

*Illustration: 4 states of a FAB shown in light and dark themes.*

- Enabled

- Hovered (8% state layer) - elevation 4

- Focused (10% state layer)

- Pressed (10% state layer)

### Measurements

#### FAB

*Illustration: FAB size measurements.*

FAB size measurements

*Illustration: FAB padding measurements.*

FAB padding measurements

#### Medium FAB

*Illustration: Medium FAB size measurements.*

Medium FAB size measurements

*Illustration: Medium FAB padding measurements.*

Medium FAB padding measurements

#### Large FAB

*Illustration: Large FAB size measurements.*

Large FAB size measurements

*Illustration: Large FAB padding measurements.*

Large FAB padding measurements

### Baseline tokens & specs

Use the table's menu to select a token set. This only includes tokens for small and surface FABs, which are both no longer recommended. It doesn't include other colors, or large or regular FABs, since those are still currently used.

Close
