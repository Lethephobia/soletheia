# Color system — Overview

[Official article](https://m3.material.io/styles/color/system/overview) · [Topic index](../../../../styles.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

The Material color system includes:

- Built-in set of accessible color relationships For example, a dark surface color is algorithmically paired with a light text label color so the UI automatically meets contrast requirements. More on color relationships

- 26+ color roles Color roles are assigned to UI elements based on emphasis, container type, and relationship with other elements. This ensures proper contrast and usage in any color scheme. More on color roles mapped to Material Components

- Built-in dark theme A dark theme is a low-light version of a UI that displays mostly dark surfaces. colors

- Static baseline color scheme Baseline is the default static color scheme for Material products. It includes colors for both light and dark themes. More on the baseline color scheme with default colors assigned to each color role

- Dynamic color Dynamic color takes a single color from a user's wallpaper or in-app content and creates an accessible color scheme assigned to elements in the UI. More on dynamic color features including user-generated User-generated color dynamically creates a color scheme from a user's wallpaper. More on user-generated color and content-based color Content-based color dynamically creates a color scheme from in-app content like a music album or book cover. More on content-based color

Learn how the system works

*Illustration: Introduction to color guidance*

Learn about the value and function of Material 3’s dynamic color system and how it differs from past color systems

View transcript  Welcome to color in Material 3. This video will introduce the purpose of color and Material 3’s algorithmic color system, or “dynamic color”. By the end of this video, you’ll understand the value and function of dynamic color and how it differs from past color systems. Color is a powerful design tool and part of the Material system along with styles like typography and shape. In products, colors and the way they’re used can be vast and varied. An app’s color scheme can express brand and style, semantic colors can communicate meaning, and color contrast supports visual accessibility. In many design systems of the past, designers manually picked app colors to support the necessary range of color applications and use cases. But Material 3 has a dynamic color system, which doesn’t rely on handpicked colors. Instead, it uses color algorithms to generate beautiful, accessible color schemes based on dynamic inputs like a user’s wallpaper. This enables greater flexibility, personalization, and expression all while streamlining work for designers and teams.

*Illustration: Primary, on primary, primary container, and on primary container roles shown in baseline light theme color scheme.*

The baseline color scheme doesn't dynamically change

*Illustration: Diagram showing an input color resulting in a simplified illustration of four roles of a color scheme. Shown in green and yellow in light theme.*

A dynamic color scheme changes the UI's colors based on different inputs, like a wallpaper

*Illustration: Diagram showing an orange input color generating a static orange color scheme for an auto heating UI element.*

Specific colors, such as semantic colors, can be set to not dynamically change

Products with   dynamic color  Dynamic color takes a single color from a user's wallpaper or in-app content and creates an accessible color scheme assigned to elements in the UI.   More on dynamic color   can automatically generate and assign colors to each element in the UI.

This provides:

- Personalized UI

- Accessible contrast

- User-controlled contrast

- Automatic dark theme

*Illustration: Screen of an email app changing color from red to green to yellow*

The UI colors change dynamically

### Resources

| Type | Link | Status |
| --- | --- | --- |
| Design | Design Kit (Figma) | Available |
| Implementation | Android Views (MDC-Android) | Available |
| Jetpack Compose | Available |  |
| Flutter | Available |  |
| Tools | Material Theme Builder | Available |

### What's new

May 2025

#### Three levels of contrast

Color roles support three levels of contrast so people can select the one that best suits their vision needs. Contrasts also are tokenized.

*Illustration: Email app in standard contrast.*

Standard contrast

*Illustration: Email app in medium contrast.*

Medium contrast

*Illustration: Email app in high contrast.*

High contrast

August 2024

#### More colorful text and icons

The following color roles are updated in light theme to be more colorful while still having accessible color contrast:

- On primary container

- On secondary container

- On tertiary container

- On error container

Affected components:

- Badges

- Buttons - Buttons - Extended FAB - FAB - Icon buttons - Segmented buttons

- Chips

- Lists

- Menus

- Navigation bar

- Navigation drawer

- Navigation rail

- Switches

- Toolbars

*Illustration: Comparison of the color before and after the update, with FAB and button examples.*

Colors used for text and icons now appear more colorful

Oct 2023

#### Reorganized guidelines

Same color system, explained in a new way. Updated sections include:

- How the system works

- Advanced customizations

- Color resources

*Illustration: Diagram illustrating guidelines being reorganized*

The guidelines have been reorganized and updated

Feb 2023

#### Tone-based surface colors

Tone-based surface color roles have replaced the previous approach of surfaces at +1 to +5 elevation. The new color roles are not tied to   elevation  Elevation is the distance between two surfaces on the z-axis.   More on elevation   and offer more flexibility and support for color features, such as   user-controlled contrast  User-controlled contrast is a dynamic color feature enabling users to choose from one of three levels of color contrast: standard, medium, and high.   More on user-controlled contrast  .

*Illustration: Simplified tablet UI showcasing the application of surface roles, shown in light theme*

New tone-based surface colors offer more flexibility and support

Technical changes were made to align the color system with Android SysUI:

- Updated the default light theme surface from tone 99 to tone 98

- Updated the chroma for the neutral palette, increasing it from 4 to 6

- Slightly darkened surface roles in dark theme

*Illustration: Before and after swatch of the default light theme surface, showcasing the difference in chroma and tone*

Changes in tone and chroma in the default light theme surface

Feb 2023

#### Additional accent colors

Additional accent colors in the scheme provide more flexibility and choice for color application. In particular, a new set of   fixed colors  Fixed colors keep the same color value in light and dark themes, as opposed to regular container colors, which change tone between themes, or static colors, which don't change at all.   More on fixed colors   for the primary, secondary, and tertiary accent groups provide colors which stay the same across light and dark themes.

*Illustration: Fab and star icon show in fixed and fixed dim roles, in both light and dark theme*

Additional accent colors provide more choice for color application
