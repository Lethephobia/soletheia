# Toolbars — Accessibility

[Official article](https://m3.material.io/components/toolbars/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to the following with assistive technology:

- Navigate and activate any actions in the toolbar

- Select a destination from a menu

- Activate a back button

- Maintain access to toolbar controls when the content is scrolled or collapsed

### Interaction & style

The toolbar has no interactions by default. All interactions are with the elements placed inside.

Touch

- When tapping on an icon button in the toolbar, a touch ripple appears, indicating interaction feedback.

*Illustration: An animation of the user tapping on an action item and the ripple effect being shown.*

Touch: Tap

Cursor

- When hovered, the hover state provides a visual cue to the user that the element is interactive.

- When clicked (in both active and inactive states), a ripple appears, showing the user feedback.

*Illustration: A mouse hovering over a button in the top app bar, then clicking.*

Cursor: Hover, Click

#### Initial focus

Focus lands on the first interactive element.

Use Tab to navigate through all other actions.

*Illustration: Navigating the top app bar using arrow or tab on a keyboard.*

Use Tab to navigate through interactive elements

*Illustration: Activating actions in the top app bar using space or enter on a keyboard.*

Use Space or Enter to activate actions

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab or Arrows | Navigate between interactive elements |
| Space or Enter | Activate the focused element |

#### Labeling elements

On web, the toolbar container should have the toolbar role.

On mobile, it can be a generic container.

All actions inside the toolbar should follow their respective accessibility guidelines.

*Illustration: A toolbar on web, with a “toolbar” role label.*

On web, use the toolbar role
