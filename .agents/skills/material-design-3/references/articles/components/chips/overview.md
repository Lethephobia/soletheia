# Chips — Overview

[Official article](https://m3.material.io/components/chips/overview) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-12-22.

## M3 Expressive

A filter chip narrows the content being viewed. An input chip represents one item entered by the user. For contextual actions or suggestions, use extra-small outlined or elevated buttons with the square shape option.

### Availability & resources

Check platform support before assuming that the defaults match the illustrations. Compose lists the Expressive filter, elevated filter and input chips as vibrant variants. The overview lists Flutter chips without a separate Expressive implementation. Android Views and Web do not list Expressive support in this snapshot.

### August 2026 update

| Feature | M3 baseline | M3 Expressive |
| --- | --- | --- |
| Variants | Assist, filter, input, suggestion | Filter, input |
| Unselected corners | 8dp | 12dp |
| Selected corners | 8dp | Fully rounded |
| Gap between elements | 8dp | 4dp |
| Leading visual | Icon or avatar | 18dp icon or 24dp avatar with different edge insets |

The people input variant stays fully rounded in both states. Selection also changes the color roles. See [Specs](specs.md) for the edge insets in the diagrams and [Guidelines](guidelines.md) for when to show a check, menu or removal action.

## Earlier updates

Aug 2024

Updated stroke color from outline to outline variant.

*Illustration: A chip with a clear outline is now a chip with a subtle outline.*

The stroke color was softened to improve visual hierarchy between chips and buttons

### Differences from M2 to baseline M3

- Color: New color mappings and compatibility with dynamic color Dynamic color takes a single color from a user's wallpaper or in-app content and creates an accessible color scheme assigned to elements in the UI. More on dynamic color

- Shape: Rounded rectangle

- Variants: Action chips have been separated into assist chips Assist chips represent smart or automated actions that can span multiple apps, such as opening a calendar event from the home screen. and suggestion chips Suggestion chips help narrow a user’s intent by presenting dynamically generated suggestions, such as suggested responses or search filters. . Choice chips are now a subset of filter chips Filter chips use tags or descriptive words to filter content. They can be a good alternative to toggle buttons or checkboxes.

*Illustration: M2 chip variants.*

M2: Variants of chips are input, choice, filter, and action chips

*Illustration: M3 chip variants.*

M3: Variants of chips updated to assist, filter, input, and suggestion chips
