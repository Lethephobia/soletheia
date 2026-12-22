# Chips — Accessibility

[Official article](https://m3.material.io/components/chips/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-12-22.

### Use cases

People should be able to do the following with assistive technology:

- Use a chip to perform an action

- Navigate to a chip

- Activate a chip

### Interaction & style

The chip label needs at least 3:1 contrast with the background.

Give an actionable chip a button role. Expose its state and any additional action. For a mutually exclusive set, use radio semantics. Provide a visible interaction cue through context, a group label, an icon or a sufficiently contrasting outline. Keep keyboard focus distinct from selection.

*Illustration: The chip label needs to pass 3:1 contrast.*

High contrast helps differentiate chips clustered together

#### Reflow methods

When there are too many chips to fit on one row, provide a way to display them all at once and avoid scrolling.

Reflow method: Use a button as a leading element to reflow the horizontal list. This should shift down the content below and make room for all chips to show.

*Illustration: Selecting a leading button pushes chips previously reachable only by scroll below, making them all visible.*

The Show all button is used to reflow the list, displaying all chips at once and pushing down the content below

Menu method: Create a leading button to display all chip options in a menu. Use this option to avoid shifting the position of the content below.

Don’t use the menu method on chips with a second action, like a remove icon.

*Illustration: Selecting a filter button produces a menu with all previously hidden chips visible.*

The Show all leading button shows a menu of chip options, keeping the place of content below

#### Avoid applying density by default

Don't apply density to chips by default — this lowers their targets below our best practice of 48x48 CSS pixels. Instead, give people a way to choose a higher density, like selecting a denser layout or changing the theme.

To ensure that this density setting can be easily reverted when it's active, keep all the targets to change it at minimum 48x48 CSS pixels each.

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Moves focus to enabled chip or chip group |
| Space or Enter | Activates, selects, or deselects the focused chip |
| Backspace or Delete | Removes currently focused input chip |
| Arrows | Moves focus between chips |

### Labeling elements

| Element | Accessible name | Semantics |
| --- | --- | --- |
| Decorative icon or image | Omit | Exclude from the accessibility tree |
| Action or menu chip | Visible label | Button, with menu state if applicable |
| Independently selectable chip | Visible label | Button with selection state |
| Single choice in a set | Visible label | Radio button with checked state |
| Remove as the only action | Removal action and item label | One button |
| Edit or select plus remove | Item label and separate removal label | Two independently focusable controls |

The accessibility label for a chip is the chip's label text. Additional actions, like remove, are labeled separately.

*Illustration: Accessibility tags for a chip.*

Accessibility tags should include both the label and role

#### Multi-select

For multi-select chip sets, Space or Enter will select the focused chip and allow you to select all of the chips. Space or Enter will also deselect a focused selected chip.

*Illustration: Accessibility tags for a multi-select chip.*

While multiple chips can be selected, only one can be in focus

#### Drop-down list

The accessibility label should align with each list item’s text label.

When an icon repeats the text, mark the icon as decorative so the item label is spoken once.

*Illustration: Accessibility tags for a drop-down list chip.*

The accessibility label should be the text label

#### Input chip remove action

Use a trailing removal icon for removable input chips. Label the action with the item it removes. Each action needs a target of at least 48 × 48dp. Keep two-action chips at least 88dp wide and ensure their targets do not overlap.

Each chip is a focusable element.

- If a chip only has a remove icon, the entire chip and icon are one focusable element.

- If a chip has a second action, like select, then the chip content and remove icon are two separate focusable elements.

*Illustration: A focused remove action within a chip.*

The remove action is focused when the chip can also be selected

#### Showing chip interactivity

Material requires that chips use a secondary indicator to show that they are interactive in context, allowing users with low vision and cognitive disabilities to see them.

Use one of the following methods:

- Add a label before the chip group suggesting interaction, such as Select type

*Illustration: Label saying “Select type” above a series of chips, with “Extra soft” selected.*

Labels introducing a chip group can indicate that they are selectable

- Provide interactive page context, such as Filter results, indicating chips can be selected to narrow results

*Illustration: Page context saying “Filter results” above chips listing different categories.*

Page context can indicate how search results will be narrowed by selecting chips

- Use the outline color role, instead of outline variant, to ensure a minimum 3:1 contrast

- Include an interactive chip label, such as Turn on lights, or leading icon

*Illustration: A selectable chip with more pronounced outline stroke.*

Chips can show they are interactive with a darker outline color stroke

*Illustration: A chip labeled “Turn on lights” with a leading icon related to lights.*

Chips can also use a leading icon or label to show interactivity
