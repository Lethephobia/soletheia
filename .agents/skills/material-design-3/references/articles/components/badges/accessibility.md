# Badges — Accessibility

[Official article](https://m3.material.io/components/badges/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to use assistive technology to:

- Understand the dynamic information conveyed in badges, such as counts or labels

- Address badge announcements by selecting corresponding navigation destinations

### Interaction & style

Badges are most commonly used within other components, such as   navigation bar  Navigation bars let people switch between UI views on smaller devices.   More on navigation bars  ,   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  ,   app bars  App bars display navigation, actions, and text at the top of a screen.   More on app bars  , and   tabs  Tabs organize content across different screens and views.   More on tabs  .

When a badge is used to indicate an unread notification, the badge gets hidden once it's selected.

*Illustration: An animation of a badge disappearing once it's tapped.*

### Visual indicators

Badges use a color intended to stand out against labels, icons, and navigation elements. Use the default color mapping to avoid color conflict issues.

*Illustration: Diagram of large and small badges showing that they need to pass 3 to 1 contrast.*

**Do**

Badges must use default color with at least 3:1 contrast

*Illustration: Diagram of large and small badges not passing 3 to 1 contrast.*

**Don’t**

Avoid using custom color roles for the badge container and label text. If custom roles are necessary, make sure they have contrast of at least 3:1.

### Labeling elements

The   accessibility  Accessible design makes products usable for people with all kinds of abilities.   More on accessibility   label for a badge item will be read after its navigation destination. Any numerical badges will have their number read, while non-counting badges will simply announce New notification.

*Illustration: Navigation bar highlighting numerical badge.*

Numerical badges will have their number read

*Illustration: Navigation bar highlighting non-counting badge.*

Non-counting badges will simply announce New notification
