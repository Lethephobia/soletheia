# Sliders — Overview

[Official article](https://m3.material.io/components/sliders/overview) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

- Three variants: Standard, centered, range

- Has five sizes, vertical and horizontal orientation, and an optional inset icon

- Sliders should present the full range of available values

- The slider value should take effect immediately

*Illustration: A vertical slider changes the brightness of bedroom lights.*

Sliders change values along a range

### Availability & resources

Close

### M3 Expressive update

May 2025

The slider includes expressive configurations for orientation, shape sizes, and an inset icon. More on M3 Expressive

Updated on Android Views (MDC-Android) and Jetpack Compose.

Variants and naming:

- Changed continuous slider to standard slider

- The discrete slider is now the stops configuration

New configurations:

- Orientation: Horizontal, vertical

- Optional inset icon (standard slider only)

- Sizes: XS (existing default), S, M, L, XL

*Illustration: 3 M3 Expressive sliders.*

- Standard slider

- Centered slider

- Range slider

### Previous updates

#### Visual refresh to improve non-text contrast

Dec 2023: Updated on Android Views (MDC-Android) and Jetpack Compose.

- Configuration: Added centered configuration and range selection

- Shape: New shape for slider tracks and handles. Slider elements change shape when selected.

- Motion: Slider handle adjusts width upon selection. Slider tracks adjust in shape when sliding to the edge.

- Color: Refreshed color mappings

*Illustration: M3 visually-refreshed slider.*

M3 visual refresh: Sliders have a stop indicator, larger label text, and a vertical handle that narrows when pressed. Centered sliders start from the middle instead of the leading edge.

### Differences from M2

- Color: New color mappings and compatibility with dynamic color Dynamic color takes a single color from a user's wallpaper or in-app content and creates an accessible color scheme assigned to elements in the UI. More on dynamic color

*Illustration: M2 slider.*

M2: Sliders have a circular handle and a small label when pressed

*Illustration: Original M3 slider.*

M3: Sliders have new color mappings and support dynamic color
