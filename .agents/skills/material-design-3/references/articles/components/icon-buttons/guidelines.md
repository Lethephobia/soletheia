# Icon buttons — Guidelines

[Official article](https://m3.material.io/components/icon-buttons/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Illustrative example of icon buttons in a variety of sizes and shapes.*

Icon buttons can be a wide variety of sizes, shapes, and colors. When placed in a button group, adjacent icon buttons respond to one another when pressed.

### Usage

Use icon buttons to display common actions. There are two variants: default and toggle.

- Default icon buttons can open other elements, such as a menu Menus display a list of choices on a temporary surface. More on menus or search Search lets people enter a keyword or phrase to get relevant information. More on search .

- Toggle icon buttons can represent binary actions that can be toggled on and off, such as favorite or bookmark.

Icon buttons can be placed directly on the background or in most container components, such as   cards  Cards display content and actions about a single subject.   More on cards  ,   app bars  App bars contain page navigation and information at the top of a screen   More on app bars  , and   toolbars  Toolbars display frequently used actions relevant to the current page.   More on toolbars  .

Multiple icon buttons can be placed in a   standard button group  Standard button groups add interactions between adjacent buttons when they're pressed.   to add interaction and motion between the buttons when pressed. More about standard button groups

*Illustration: Icon buttons in a toolbar.*

Icon buttons can be used within other components, such as in a toolbar or card

#### Color

There are four icon button color styles, in order of emphasis:

- Filled

- Tonal

- Outlined

- Standard

For the highest emphasis, use the filled style. For the lowest emphasis, use standard.

*Illustration: Diagram of default and toggle icon buttons in 4 color styles.*

The default (left) and toggle (right) icon buttons are available in all four color styles

Use a filled, tonal, or outlined icon button when the button needs more visual separation from the background.

Choose the right style and emphasis for the situation.

*Illustration: ‘Heart” icon on a background about a cooking show.*

**Do**

Use icons with a background to make them easy to see on any surface

*Illustration: Text button and icon button in an app together.*

**Do**

When mixing button variants, use color styles to make the primary action clear

Use the filled style for visual impact and key actions that require high emphasis.

Avoid overusing the filled style on a screen. Use them sparingly.

*Illustration: Cards that swipe to reveal buttons with actions.*

Use filled icon buttons for high emphasis actions, such as downloading or deleting

Use the tonal style as a middle ground between filled and outlined icon buttons. It’s useful for secondary actions paired with a high emphasis action.

For example, use the tonal style for actions like Raise hand in a video meeting. When selected, its visual emphasis is greater than the outlined menu button, but less than the filled End call button.

*Illustration: Icons found on the bottom of a telephone screen, including a “hang up” icon with a bright red tone.*

Leverage the different color styles to establish emphasis and direct people to important actions

Use the outlined style for medium-emphasis buttons. It’s useful when the button isn’t the main focus of the interaction, such as browsing through sets of cards.

Use the standard style for low-emphasis buttons, or when placing buttons on a colorful surface.

*Illustration: Left and right arrow outlined icon buttons indicating that more cards are available to browse.*

Outlined buttons indicate that more content is available without grabbing attention

#### Size & width

Icon buttons are available in five different sizes:

- Extra small - 32dp

- Small - 40dp (default)

- Medium - 56dp

- Large - 96dp

- Extra large - 136dp

And three widths:

- Default

- Narrow

- Wide

Use size and width to provide emphasis and visual hierarchy in a page with multiple buttons. The main action should be the most visually prominent, whether through color or size, like starting and stopping a timer or playing and pausing a song.

*Illustration: Variety of buttons in a timer app.*

Use different button colors and sizes to provide visual hierarchy and emphasize primary actions

Not all icon buttons will need to emphasize a primary and secondary action.

When buttons have a similar importance, they should be the same size.

*Illustration: Uniform button sizes in a calculator app.*

When everything should have the same emphasis, use icon buttons that are the same size

### Anatomy

*Illustration: Diagram of anatomy of outlined, standard, and filled icon buttons.*

- Icon

- Container

#### Icon

Icons visually communicate the button’s action. Their meaning should be clear and unambiguous. Browse popular icons

Default icon buttons should use filled icons.

Toggle buttons should use an outlined icon when unselected, and a filled version of the icon when selected.

*Illustration: “Heart” icon in a restaurant app.*

Ensure the meaning of the icon is clear, such as a heart indicating Favorite

##### Icon accessibility requirements

For selected toggle buttons, if a filled version of an icon doesn’t exist, increase the icon weight to semibold. If semibold doesn’t provide enough visual change, use bold.

This is to ensure that selection is communicated through at least two properties, rather than just color. This requirement doesn't apply to default non-toggle buttons.

*Illustration: Selected, semi-bold icon in a text editing app.*

Icons without a fill should be semibolded when selected

#### Container

The container provides increased contrast and hierarchy in places that need more visual separation from the background or other elements.

*Illustration: Container separating a video call preview with actions you can take.*

The container provides visual separation from the background image

### Placement

Icon buttons are commonly used in other components, such as   app bars  App bars contain page navigation and information at the top of a screen   More on app bars   and   cards  Cards display content and actions about a single subject.   More on cards  .

These buttons should be used for common, easily understandable actions.

Only use a few icon buttons at once.

*Illustration: App bar with icon buttons.*

App bars often contain icon buttons

In dense layouts, group popular actions by placing many icon buttons next to each other in components like a   toolbar  Toolbars display frequently used actions relevant to the current page.   More on toolbars   or   button group  Button groups organize buttons and add interactions between them.   More on button groups  .

These components draw attention or add interaction between buttons.

*Illustration: Toolbar with icon buttons and FAB.*

A toolbar is a collection of icon buttons and other components

### Behavior

#### Hover

On hover, the icon button displays a tooltip describing its action, rather than the name of the icon itself.

*Illustration: The text Add to favorites appears as a tooltip when the curser is placed on a heart shaped icon.*

The tooltip label text should be clear and concise

#### Selection

Toggle icon buttons allow a single choice to be selected or deselected, such as adding or removing something from favorites.

When placed in a   button group  Button groups organize buttons and add interactions between them   More on button groups  , icon buttons change shape to help the selected button stand out.

More on button groups

*Illustration: A star-shaped toggle icon button to add or remove a song from favorites.*

**Do**

Use toggle icon buttons when the icon can be selected

*Illustration: A toggle icon button to open an overflow menu.*

**Don’t**

Don’t use toggle icon buttons for actions that don’t have a selected state, such as an icon button for an overflow menu

The icon should become filled to represent selection.

If a filled version of the icon doesn't exist, use semibold weight instead.

*Illustration: An outlined-style bookmark icon in an unselected state changing to a filled-style selected state.*

When making a selection, such as bookmarking or saving a video, the icon transitions from outlined (unselected) to filled (selected)
