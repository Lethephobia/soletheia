# FAB menu — Specs

[Official article](https://m3.material.io/components/fab-menu/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Variants

*Illustration: The FAB menu in its single variant.*

There’s one variant of FAB menu

| Variant | M3 | M3 Expressive |
| --- | --- | --- |
| FAB menu | -- | Available |

### Configurations

*Illustration: 3 color configurations of FAB menus.*

Three color sets:

- Primary

- Secondary

- Tertiary

| Category | Configuration | M3 | M3 Expressive |
| --- | --- | --- | --- |
| Color | Primary set, secondary set, tertiary set | -- | Available |

### Tokens & specs

Use the table's menu to switch token sets. The FAB menu has a common token set and six color sets, three for each element (close button and menu item). Learn about design tokens

Close

### Anatomy

*Illustration: 2 elements of a FAB menu.*

- Close button

- Menu item

*Illustration: 5 FAB menus showing the range of 2–6 items.*

The FAB menu can have up to six items

### Color

Color values are implemented through design tokens. For designers, this means working with color values that correspond with tokens. In implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: 12 colors of the FAB menu.*

- On primary container

- Primary container

- On primary

- Primary

- On secondary container

- Secondary container

- On secondary

- Secondary

- On tertiary container

- Tertiary container

- On tertiary

- Tertiary

### States

States are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

#### Close button

*Illustration: 4 states of the FAB menu close button.*

Close button states in light and dark themes:

- Enabled

- Hovered

- Focused

- Pressed

#### Menu item

*Illustration: 4 states of the FAB menu items.*

Menu item states in light and dark themes:

- Enabled

- Hovered

- Focused

- Pressed

### Measurements

FAB menu items share the same measurements as the medium   button  Buttons let people take action and make choices with one tap.   More on buttons   specs.

The close button should always be 56dp.

*Illustration: FAB menu size measurements.*

FAB menu size measurements

The FAB menu animates from the top trailing edge of the FAB to ensure a smooth animation.

*Illustration: FAB on a mobile screen with 16dp margins annotated.*

The FAB should always have 16dp margins

*Illustration: FAB menu opened from a FAB has matching margins of 16dp.*

The close button and FAB share the top trailing corner as an anchor and appear in the same place

Larger FABs will place the FAB menu slightly higher, with larger margins underneath.

*Illustration: Medium FAB on a mobile screen with 16dp margins annotated.*

The medium FAB placement has 16dp margins

*Illustration: FAB menu opened from the medium FAB has a 40dp margin from bottom of screen.*

The close button is placed higher to align with the top of the medium FAB

*Illustration: Large FAB on a mobile screen with 16dp margins annotated.*

The large FAB placement has 16dp margins

*Illustration: FAB menu opened from the large FAB has a 56dp margin from bottom of screen.*

The close button is placed higher to align with the top of the large FAB

On web, the FAB menu opens from the FAB, and inherits its states and specs from the baseline   menu  Menus display a list of choices on a temporary surface.   More on menus   component.

The gap between the FAB and menu can vary, but 4dp is recommended.

*Illustration: FAB menu on web states and specifications.*

Spacing and interaction on FAB menu for web:

- Enabled

- Hovered

- Selected
