# Search — Overview

[Official article](https://m3.material.io/components/search/overview) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

- Use search for navigating a product with queries

- A search bar can include a leading search icon, hinted search text, and optional trailing icons

- Search can display suggested keywords or phrases as a person types

- A search bar displays search suggestions or results in a list Lists are continuous, vertical indexes of text and images. More on lists

- Use a search app bar App bars contain page navigation and information at the top of a screen. More on app bars to provide an emphasized, global entry-point

*Illustration: Mobile UI shows a person typing into an email search bar. It expands to show a list of results.*

When inputting text, search suggestions or results appear below the search bar

### Availability & resources

Close

### M3 Expressive update

Search has a new visual style, motion, and more flexibility for trailing icons. More on M3 Expressive

February 2025

Naming

- Search bar and search view are now collectively named search

Configurations

- Styles: Search can be contained (recommended) or divided

- Gaps can separate results into groups

Motion

- The search bar grows wider when focused

Supported platforms:

- Jetpack Compose

*Illustration: A recipe search with “Search recipes” hinted text, “Mexican dishes” is entered, then results appear in a list.*

The contained search style features a persistent, filled search container

### Differences from M2 to M3 baseline

- Color: New color mappings and compatibility with dynamic color Dynamic color takes a single color from a user's wallpaper or in-app content and creates an accessible color scheme assigned to elements in the UI. More on dynamic color

- Elevation: Lower elevation and no shadow by default

- Name: Search was formerly known as open search bar

- Variants: Two official variants of search components: search bar and search view

*Illustration: M2 open search bar.*

M2 open search bars were square and elevated

*Illustration: M3 search bar.*

M3 search bars are rounded, use tonal surface, and support dynamic color
