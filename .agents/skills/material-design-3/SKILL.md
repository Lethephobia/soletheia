---
name: material-design-3
description: Use Google's Material Design 3 and M3 Expressive guidelines when choosing, designing, implementing, or reviewing UI components, adaptive layouts, interaction states, visual roles, and accessibility. Includes an offline, article-level reference for the official design system.
---

# Material Design 3

Start with the decision being made, then read the relevant articles. A component's Guidelines describe its use; Specs give variant-specific measurements and states; Accessibility covers input, focus and labels. Check Overview for Expressive changes and platform availability. A screenshot illustrates one configuration.

| Decision | Where to look |
| --- | --- |
| Choose an action, navigation, selection, input, feedback or containment component | [Components](references/components.md) |
| Adapt panes, handle different inputs, structure accessible content, or write UI copy | [Foundations](references/foundations.md) |
| Apply color, typography, elevation, icons, shape, motion or spacing | [Styles](references/styles.md) |
| Identify platform resources or check the design system's introduction | [Getting started and development](references/platforms.md) |

For example, to design adjacent **Send** and **Swap** actions, read the [button group guidelines](references/articles/components/button-groups/guidelines.md), [specs](references/articles/components/button-groups/specs.md), and [accessibility article](references/articles/components/button-groups/accessibility.md). The standard group supports labels and hugs its contents on a single line. Pressing a button changes its width and shape and affects its immediate neighbors. Choose the connected variant for selectable options. Check the size-specific spacing table before choosing a gap.

## Using the reference

Each local article links to its official source. Cite that page for the design rule, and identify project-specific choices separately. Consult the installed UI library for API support. Apply component-specific guidance before general heuristics, including for disabled states, touch targets and text scaling.

The snapshot covers the official Foundations, Styles, Components and Develop sitemap sections, plus Get Started. It contains the English article text, headings, tables, and available figure descriptions from November 27, 2026. Visit the source for playable motion examples, visual diagrams, and interactive token configurations. Blog posts, external SDK documentation and design kit downloads are outside the snapshot.

For current guidance, open the official article. If the HTTP reader returns a JavaScript prompt, open the same URL in a JavaScript-enabled browser, wait for the article and selected tab to render, and read the full panel. For dimensions, verify the variant, size and state in Specs. For visual or motion questions, inspect the illustrated examples as well as the text.

### Updating the snapshot

1. Compare the local article paths with the [official sitemap](https://m3.material.io/sitemap.xml). Include Get Started, which is linked from the site's navigation.
2. Read new or changed article panels in the browser. Preserve the meaning of headings, tables, captions, and Do/Don't pairs. Keep the Google attribution, source URL, license and adaptation date in each file.
3. Update the relevant topic index. Check local links, article coverage, and the updated guidance against a realistic UI decision before using it.

The archived articles are by Google's Material Design team and adapted to Markdown under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The original licensing statement is in [Get Started](https://m3.material.io/get-started).
