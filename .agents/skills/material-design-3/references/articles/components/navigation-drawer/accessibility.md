# Navigation drawer — Accessibility

[Official article](https://m3.material.io/components/navigation-drawer/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

The navigation drawer is no longer recommended in the Material 3 Expressive update. For those who have updated, use an expanded navigation rail, which has mostly the same functionality of the navigation drawer and adapts better across window size classes.

### Use cases

Users should be able to:

- Move between navigation destinations with assistive technology

- Select a particular navigation destination from a set

- Get appropriate feedback based on input Device inputs provide interactive control of an app. Common inputs include a mouse, keyboard, and touchpad. More on inputs type

### Interaction & style

Touch

- When a navigation item is tapped, the active indicator appears in place, providing feedback to the user that it is selected

- A touch ripple passes through the indicator

- The icon switches from outlined to filled

- The icon changes color, becoming darker

*Illustration: Active indicator and other visual cues appear when nav drawers are tapped.*

Touch: Tap

Cursor

- When hovered, the hover A hover state communicates when a user has placed a cursor above an interactive element. More on hover state indicator appears providing a visual cue that the destination is interactive

- When clicked, a ripple passes through the indicator

- The icon switches from outlined to filled

- The icon changes color, becoming darker in light theme and lighter in dark theme, to increase the contrast

*Illustration: When a cursor goes over a navigation drawer, a hover indicator appears. When tapped, the active indicator appears.*

Cursor: Hover, Click

### Initial focus

Initial focus lands directly on the first navigation item, since that is the first interactive element of the component.

*Illustration: 1. Tab lands on the first navigation item, Inbox. 2. Down arrow to get to the second navigation item, Outbox.*

Focus lands on first navigation item

### Closing

The modal navigation drawer can be dismissed by selecting the scrim that covers the rest of the screen.

*Illustration: A navigation drawer with a scrim covering the body content. A touch target is selecting the scrim.*

Select the scrim to close the navigation drawer

### Visual indicators

Icons are the primary focus of the navigation and such give the dominant cue of its   state  States show the interaction status of a component or UI element.   More on states  . Use a filled icon for the selected destination to differentiate from the outlined icons of non-selected destinations.

*Illustration: Space + enter is used to select the navigation item inbox.*

The navigation item is selected via Space/Enter

*Illustration: A navigation drawer with the home destination using a filled icon.*

**Do**

Use a filled icon for the selected navigation destination to differentiate from the other destinations

*Illustration: A navigation drawer with the home destination using an outlined icon.*

**Don’t**

Avoid keeping the icon style for the selected navigation destination the same as unselected destination's icons. This removes an important visual indicator of which destination is active.

*Illustration: A selected home icon using a filled icon and active indicator and a unselected home icon using an outlined icon.*

When selected, the icon fills, darkens in light theme (or lightens in dark theme), and is backed by an active indicator shape

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Focus lands on the first navigation destination |
| Space or Enter | Selects the focused navigation destination, and focus moves to the newly opened section (if applicable) |
| Arrow | Navigate between destinations within the navigation drawer |

### Labeling elements

The   accessibility  Accessible design makes products usable for people with all kinds of abilities.   More on accessibility   label for a navigation item is typically the same as the destination name.

If the UI text is correctly linked, assistive tech (such as a screenreader) will read the UI text followed by the component’s role.

For Android Views (MDC-Android), a more descriptive accessibility label is not available to be set and the role is not announced.

*Illustration: A navigation drawer item’s label text and accessibility label both read “photos.” The role is “tab.”*

A navigation drawer’s accessibility label can incorporate its adjacent UI text

When the visible UI text is ambiguous, accessibility labels need to be more descriptive. For example, a navigation destination visibly labeled Recents would benefit from additional information in its accessibility label to clarify the destination’s intent.

*Illustration: A navigation drawer item’s label text is “recents”, the accessibility label is “recent images.” The role is “tab.”*

While the visible label text reads Recents, the accessibility label for this destination clarifies its function: Recent images
