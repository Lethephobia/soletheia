# Tooltips — Accessibility

[Official article](https://m3.material.io/components/tooltips/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to do the following using assistive technology:

- Receive a tooltip message

- Activate a tooltip with a keyboard or switch input

### Interaction & style

Plain and rich tooltips without required actions should remain on screen long enough for people to receive the information without disrupting their existing flow or task.

*Illustration: A cursor hovers over an icon that identifies it as a star, which remains after moving away.*

**Do**

Plain tooltips should remain on the screen temporarily after the cursor moves away

Tooltips can appear when an actionable element, like a button or navigation rail, is hovered or focused. However, this tooltip shouldn’t hide crucial information.

Rich tooltips can also appear by selecting an element instead of hovering or focusing on it.

*Illustration: A cursor hovers over a favorite button producing text about finding this item later in favorites.*

Tooltips can appear on hover or focus to explain actions

*Illustration: An information button in a selected state produces text about finding this item later in favorites.*

Rich tooltips can appear when an element is selected

### Focus order

Tooltip containers should not block important information or prevent a person from completing an action.

Focus order within the rich tooltip moves top to bottom between interactive elements.

Avoid trapping screen reader and keyboard focus on rich tooltips.

People should be able to move linearly through the rest of the page.

*Illustration: Different elements of a rich tooltip are given a focus order, moving from parent element to inline link to text button.*

- Parent element

- Inline link

- Text button

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Focus lands on button, if available |
| Space or Enter | Activates the focused element |

### Labeling elements

Tooltips should have the Tooltip role, or similar.

Label all elements in the tooltip according to their own accessibility guidance.

*Illustration: A rich and plain tooltip with all elements matched to accessibility labels.*

The tooltip container should have the Tooltip role
