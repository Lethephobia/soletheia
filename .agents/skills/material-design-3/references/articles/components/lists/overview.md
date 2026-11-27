# Lists — Overview

[Official article](https://m3.material.io/components/lists/overview) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

- Use lists to help people find a specific item and act on it

- Order list items in logical ways, like alphabetical or numerical

- Keep items short and easy to scan

- Show icons, text, and actions in a consistent format

- Choose between standard and segmented styles

*Illustration: 1 list contains 3 items, each with a label text, supporting text, and trailing text. A music app shows list items with leading images.*

A list item's label text, supporting text, image, and trailing icon can be customized to create a variety of lists

### Availability & resources

Close

### M3 Expressive update

Lists have a new segmented visual style, improved selection treatment, and support for slots. More on M3 Expressive

December 2025

Variants:

- Added expressive list - Recommended for new designs

- List ( baseline Baseline variants are the original M3 component designs. They may not have the latest features introduced in M3 Expressive, like updated motion, shapes, type, and styles. More on M3 Expressive ) is still available

New visual styles:

- Standard or segmented

- Highlighted selection states

- Flexible slots

Supported platforms:

- Android Views (MDC-Android)

- Jetpack Compose

*Illustration: 2 party planning lists with 2 completed list items each. In 1 list, the selected items are highlighted.*

Expressive lists feature improved selection states

### Differences from M2 to M3 baseline

- Color: New color mappings and compatibility with dynamic color Dynamic color takes a single color from a user's wallpaper or in-app content and creates an accessible color scheme assigned to elements in the UI. More on dynamic color

- Layout: Padding and spacing rules are updated to be more consistent

- Height: The tallest element within a list item determines the list item’s height - either 56dp, 72dp, or 88dp

- Alignment: - In most cases, elements in a list item are middle-aligned - If a list is 88dp or larger, or contains three or more lines of text, elements are top-aligned

*Illustration: 3 variants of lists in M2.*

M2: Non-standard heights and alignments

*Illustration: 3 variants of lists in M3 baseline.*

M3 (baseline): Standardized heights and alignments
