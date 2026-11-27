# Designing — Overview

[Official article](https://m3.material.io/foundations/designing/overview) · [Topic index](../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

Designing and implementing accessible product experiences involve a range of considerations. The framework Material uses draws on WCAG standards and industry best practices.

The three stages described in these tabs help translate a visual UI into a text-based, linear user experience that maps to code. Color and contrast also support accessible navigation.

#### Accessibility markup

Accessibility markup is an integral part of creating documentation for design specs.

*Illustration: Diagram of switches showing the Tab key changing the focus to the second switch and Space/Enter corresponding to changing the state of the switch.*

1. Switch in the on state with visible focus 2. Switch in the off state with visible focus

#### Implementing accessibility

By using standard platform controls and semantic HTML (on the web), apps automatically contain the markup and code needed to work well with a platform’s assistive technology. Meeting each platform's accessibility standards and supporting its assistive technology (including shortcuts and structure) gives users an efficient experience.

*Illustration: A dialog in a UI screen requesting user confirmation to discard calendar event*

**Do**

Use native elements, such as the standard platform dialog

*Illustration: A banner requesting user confirmation to discard a calendar event*

close Don’t Be wary of using non-standard elements, such as a non-standard platform dialog to perform a standard dialog task. It requires extra testing to work well with assistive technology.
