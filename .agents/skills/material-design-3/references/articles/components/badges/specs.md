# Badges — Specs

[Official article](https://m3.material.io/components/badges/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: 5 aspects of badge anatomy on a navigation bar.*

Navigation bar

- Small badge

- Large badge container

- Large badge label

- Large badge maximum character count container

- Large badge maximum character count label

*Illustration: 5 aspects of badge anatomy on a navigation rail.*

Navigation rail

- Small badge

- Large badge container

- Large badge label

- Large badge maximum character count container

- Large badge maximum character count label

### Tokens & specs

Browse the component elements, attributes, tokens, and their values.

Close

### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

*Illustration: 5 applications of badge color on light and dark theme navigation bars.*

Badge color roles used for light and dark schemes in navigation bar:

- Error

- Error

- On error

- On error

- Error

*Illustration: 5 applications of badge color on light and dark theme navigation rails.*

Badge color roles used for light and dark schemes in navigation rail:

- Error

- On error

- Error

- On error

- Error

### Measurements

*Illustration: Annotation of badge sizes, padding, and measurements from the corner of the icon to the badge opposite corner.*

Badge padding and size measurements

| Attribute | Value |
| --- | --- |
| Small badge shape | 3dp corner radius |
| Small badge size (HxW) | 6dp |
| Large badge shape | 8dp corner radius |
| Large badge one digit size (HxW) | 16dp |
| Large badge max character count size (HxW) | 16x34dp |
| Small badge: distance from top trailing icon corner to bottom leading badge corner (HxW) | 6x6dp |
| Large badge: distance from top trailing icon corner to bottom leading badge corner (HxW) | 14x12dp |
| Large badge padding between badge and text container | 4dp |

### Configuration

Different badges are shown on navigation destinations in various   states.  States show the interaction status of a component or UI element.   More on states

*Illustration: Diagram of 3 badge variations shown on navigation destinations in various states.*

- Inactive with label - small badge

- Inactive with label - large badge

- Inactive with label - large badge max character count

- Inactive - small badge

- Inactive - large badge

- Inactive - large badge max character count

- Active with label - small badge

- Active with label - large badge

- Active with label - large badge max character count

- Active nav bar no label - small badge

- Active nav bar no label - large badge

- Active nav bar no label - large badge max character count

- Active nav rail no label - small badge

- Active nav rail no label - large badge

- Active nav rail no label - large badge max character count
