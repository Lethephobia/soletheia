# Design for desktop — Overview

[Official article](https://m3.material.io/foundations/desktop/overview) · [Topic index](../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

- People can use any Android app in a desktop environment by opening it on a Chromebook or Googlebook, docking a tablet to a folio, or connecting a phone to an external monitor

- Design apps so they’re easy to use on desktop, rather than feeling like a stretched mobile app

- Take advantage of the expanded space and longer viewing distances, and consider denser layouts that show more information at once

- Use adaptive components and layouts so apps scale smoothly across breakpoints Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes). More on breakpoints

- Support external devices for efficient navigation across every input type, including mice, trackpads, and physical keyboards

### Availability & resources

| Type | Resource | Status |
| --- | --- | --- |
| Design | M3 Design Kit (Figma) | Available |
| Android design guidelines | Available |  |
| Material layout guidelines | Available |  |
| Implementation | Android large screen dev docs | Available |
| Jetpack Compose | Available |  |
| Android media query API | Available |  |

### Design principles

#### Adaptive from the start

Adapting an app to the desktop experience shouldn’t be an afterthought. Design an app's layout and information hierarchy in a flexible and modular way, so it can seamlessly adapt from mobile to a larger screen.

More on adaptive design

*Illustration: 4 devices: tablet, mobile, laptop, and desktop.*

Design layouts to adapt seamlessly from mobile to expanded windows

#### More screen, more done

Use the expanded window to show more information in a denser layout. Don’t simply scale elements to fill empty space.

More on desktop layouts

*Illustration: Desktop document editor showing full-page text beside an open comments side panel in a single expanded window.*

On desktop, use dense layouts to take advantage of the large screen

#### Refine the motion

Desktop transitions can be faster with small elements and short distances because the screen is unobstructed. When moving large elements across long distances, slow down or simplify transitions to prevent visual overwhelm.

*Illustration: In mobile and desktop email views, a navigation rail collapses and expands at different speeds.*

Motion duration should adjust based on distance and element size

#### Multitasking at the core

People expect to work on more than one thing at a time on desktop. While the multi-window OS supports working across apps, allow people to multitask within an app too.

*Illustration: Overlapping desktop windows showing a multi-pane email app and a video playing in the left corner.*

In-app panels and multi-window views support concurrent workflows

#### Balance efficiency with simplicity

While mobile design focuses on simplicity, people expect to accomplish more in fewer steps on desktop.

Balance shorter task flows with clear layouts to avoid overwhelming people with information.

*Illustration: Desktop photo app with a collapsed navigation rail, organized multi-column image grid in the primary pane, and item details in a supporting pane.*

Desktop workflows should balance density with visual clarity

#### All input types are equally important

People frequently switch between touch, pointer, and physical keyboard inputs while on desktop. Support pointer and keyboard interactions to ensure efficient navigation across every input type.

More on desktop interactions

*Illustration: 3 inputs: hands using touch on a screen, typing on a physical keyboard, and controlling a mouse.*

Support all input types, including touch, keyboard, and pointer
