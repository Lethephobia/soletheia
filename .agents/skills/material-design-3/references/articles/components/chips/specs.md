# Chips — Specs

[Official article](https://m3.material.io/components/chips/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-12-22.

## Expressive chips

### Tokens & states

| Configuration | Shape | Container | Outline | Label and icons |
| --- | --- | --- | --- | --- |
| Standard, unselected | 12dp corners | Transparent | 1dp outlineVariant | onSurfaceVariant |
| Elevated filter, unselected | 12dp corners | surfaceContainerLow | None | onSurfaceVariant |
| Selected | Fully rounded | secondaryContainer | None | onSecondaryContainer |

A person represented by an input chip keeps the full shape even when unselected. Reserve the elevated filter for situations where the background makes a standard chip difficult to distinguish, such as an image.

Check enabled, disabled, hovered, focused, pressed and draggable states where supported. Apply the interaction state layer independently of selection. Pressing a flat chip does not raise it. Use the platform's disabled color roles and focus indicator.

### Measurements

At default text size the visible container is 32dp high. Center the label and graphics vertically. The label uses labelLarge with a 20dp line height and 6dp above and below. Allow for text scaling. A 24dp avatar has 4dp above and below, and an 18dp icon has 7dp. Keep the interactive area at least 48dp high. See [Accessibility](accessibility.md) for separate actions.

Read each diagram from the leading edge toward the trailing edge. All numbers are dp. A label at an exposed edge takes 16dp on a filter chip or 12dp on an input chip.

| Content | Leading inset | Elements and internal gaps | Trailing inset |
| --- | --- | --- | --- |
| Filter, label only | 16 | Label | 16 |
| Filter, leading icon | 8 | Icon 18 / 4 / label | 16 |
| Filter, two icons | 8 | Icon 18 / 4 / label / 4 / icon 18 | 8 |
| Input, remove action | 12 | Label / 4 / icon 18 | 8 |
| Input, avatar and remove action | 4 | Avatar 24 / 4 / label / 4 / icon 18 | 8 |

The comparison summary can suggest a 4dp outer icon inset. The dimension drawings and the leading and trailing icon padding tokens both give 8dp. Use 4dp for the internal gap and the exposed avatar edge. Keep at least 8dp **between** chips.

| Token | Value |
| --- | --- |
| `md.comp.chips.gap.horizontal` | 4dp |
| `md.comp.chips.with-leading-icon.padding.leading` | 8dp |
| `md.comp.chips.with-trailing-icon.padding.trailing` | 8dp |
| `md.comp.chips.input.with-avatar.padding.leading` | 4dp |

## Baseline chips

The following diagrams and token descriptions cover the earlier four variants. Use this section for baseline implementations.

### Assist chip

*Illustration: Assist chip diagram numbering 3 elements.*

- Container

- Label text

- Leading icon

#### Assist chip color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Assist chip diagram numbering 4 color elements.*

Assist chip color roles used for light and dark themes:

- Surface container low (optional)

- On surface

- Outline

- Primary

#### Assist chip states

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: 36 assist chips illustrating combinations of styles, selection and non-selection, and 6 interaction states.*

Selected and unselected assist chip states:

- Enabled

- Disabled

- Hovered

- Focused

- Pressed

- Dragged

#### Assist chip measurements

*Illustration: 3 assist chips with measurements shown for variants with and without a leading icon.*

Assist chip padding and size measurements

| Attribute | Value |
| --- | --- |
| Height | 32dp |
| Shape | 8dp corner radius |
| Icon size | 18dp |
| Vertical label text alignment | Center-aligned |
| Horizontal label text alignment | Start-aligned |
| Left/right padding | 16dp |
| Left/right padding with icon | 8dp |
| Padding between elements | 8dp |

### Filter chip

*Illustration: Filter chip diagram numbering 4 elements.*

- Container

- Label text

- Leading icon

- Trailing icon

#### Filter chip color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Filter chip diagram numbering 4 color elements.*

Filter chip color roles used for light and dark themes:

- On surface variant

- On secondary container

- Secondary container

- Outline variant

- Surface container low (optional)

#### Filter chip states

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: 24 filter chips showing combinations of elevated, non-elevated, selected, and non-selected styles, and 6 interaction states.*

Selected and unselected filter chip states:

- Enabled

- Disabled

- Hovered

- Focused

- Pressed

- Dragged

#### Filter chip measurements

*Illustration: 3 filter chips with measurements shown for types with and without a leading icon and trailing icon.*

Filter chip padding and size measurements

| Attribute | Value |
| --- | --- |
| Container height | 32dp |
| Container shape | 8dp corner radius |
| Icon size | 18dp |
| Vertical label text alignment | Center-aligned |
| Horizontal label text alignment | Start-aligned |
| Left/right padding | 16dp |
| Left/right padding with icon | 8dp |
| Padding between elements | 8dp |

### Input chip

*Illustration: Input chip diagram numbering 4 elements.*

- Container

- Label text

- Trailing icon

- Leading icon

#### Input chip color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Input chip diagram numbering 5 color elements.*

Input chip color roles used for light and dark themes:

- On surface variant

- Surface container low (optional)

- On surface variant

- On surface variant

- Outline variant

- Primary

- Secondary container

- On secondary container

- On secondary container

#### Input chip states

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: 33 input chips illustrating combinations of styles, selection and non-selection, and 6 interaction states.*

Selected and unselected input chip states:

- Enabled

- Disabled

- Hovered

- Focused

- Pressed

- Dragged

#### Input chip measurements

*Illustration: 2 input chips with measurements: 1 with a trailing icon only; 1 with an avatar as a leading icon and a trailing icon.*

Input chip padding and size measurements

| Attribute | Value |
| --- | --- |
| Container height | 32dp |
| Container shape | 8dp corner radius |
| Icon size | 18dp |
| Avatar shape | 12dp corner radius |
| Avatar size | 24dp |
| Vertical label text alignment | Center-aligned |
| Horizontal label text alignment | Start-aligned |
| Left padding for avatar | 4dp |
| Right padding for avatar | 8dp |
| Left/right padding for icon | 8dp |
| Padding between elements | 8dp |
| Target size for close icon | Min 48dp |

### Suggestion chip

*Illustration: Suggestion chip diagram numbering 2 elements.*

- Container

- Label text

#### Suggestion chip color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: Suggestion chip diagram numbering 3 color elements.*

Suggestion chip color roles used for light and dark themes:

- Outline

- Surface container low (optional)

- On surface variant

#### Suggestion chip states

States  States show the interaction status of a component or UI element.   More on states   are visual representations used to communicate the status of a component or interactive element. Learn more about interaction states

*Illustration: 24 suggestion chips illustrating combinations of styles across 6 interaction states.*

Selected and unselected suggestion chip states:

- Enabled

- Disabled

- Hovered

- Focused

- Pressed

- Dragged

#### Suggestion chip measurements

*Illustration: 2 suggestion chips with measurements shown for variants with and without a leading icon.*

Suggestion chip padding and size measurements

| Attribute | Value |
| --- | --- |
| Container height | 32dp |
| Container shape | 8dp corner radius |
| Icon size | 18dp |
| Vertical label text alignment | Center-aligned |
| Horizontal label text alignment | Start-aligned |
| Left/right padding without icon | 16dp |
| Left/right padding with icon | 8dp |
| Padding between elements | 8dp |
