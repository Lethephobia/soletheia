# Segmented buttons — Guidelines

[Official article](https://m3.material.io/components/segmented-buttons/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

Segmented buttons are no longer recommended in the Material 3 expressive update. For those who have updated, use the connected button group instead, which has mostly the same functionality but with an updated visual design.

*Illustration: Two types of segmented buttons.*

- Single-select

- Multi-select

### Usage

Segmented buttons help people select options, switch views, or sort elements.

*Illustration: A segmented button for switching between restaurants and bar options.*

A segmented button can help switch between viewing restaurant and bar options

There are 2 variants of segmented buttons:

- Single-select

- Multi-select

*Illustration: Side by side view of single and multi-select segmented buttons*

- Single-select segmented button can only have 1 segment selected

- Multi-select segmented button can have multiple segments selected

### Anatomy

*Illustration: Diagram of segmented button indicating 5 parts of its anatomy*

- Segment

- Container

- Icon (optional)

- Label text (optional)

- Selected icon

#### Segments

Segmented buttons can have 2-5 segments. Each segment is clearly divided and contains label text, an icon, or both.

*Illustration: Side by side view of segmented buttons each with additional segment starting from 2 to 5*

There can be anywhere from 2 to 5 segments in single-select and multi-select segmented buttons

*Illustration: Mobile UI of data usage screen with segmented button*

**Do**

Segmented buttons are best used for selecting between 2 and 5 choices

*Illustration: Incorrect use of segmented button with 6 segments*

**Don’t**

Don’t use more than five segments in a single segmented button. Choices should be scoped. If you have more than five choices, consider using another component, such as chips.

#### Container

Like   common buttons  Buttons let people take action and make choices with one tap.  , segmented buttons have fully rounded corners by default.

*Illustration: Close up detail of segmented button with fully rounded corners*

Segmented buttons have fully rounded corners

#### Icons

Icons may be used as labels by themselves or alongside text.

If an icon is used without label text, it must clearly communicate the option it represents.

*Illustration: Side by side view of segmented buttons with different configurations of icons and label text*

Segmented buttons can include icons

#### Label text

Labels should be short and succinct. If a label is too long to fit within its segment, consider using an icon alone.

*Illustration: Mobile UI of music app showing a segmented button with options for music, albums, podcasts*

Use labels that are as clear and short as possible

*Illustration: Segmented button with options for day, week, month*

**Do**

Keep labels short and consistent in length

*Illustration: Segmented button with 4 segments. 3 are next to each other. The 4th is wrapped on a new line.*

**Don’t**

Don’t allow segments to wrap onto a new line

*Illustration: Segmented button with text labels reading day, week, month*

**Do**

Use consistent label types

*Illustration: Segmented button with icons only labels for walking, transit, driving*

**Caution**

Icons can be used in place of labels, but they must clearly communicate their meaning

*Illustration: Segmented button with 2 icon only options indicating favorite and bookmark and 3rd option with text label reading recent*

**Don’t**

Avoid mixing icon-only labels with text labels. Choose one label type and use that type for all segments.

### Single-select

Use a single-select segmented button to select one option from a set, switch between views, or sort elements from up to five options.

For example, use a single-select segmented button to choose one of a set of sizes, such as this beverage size selector.

*Illustration: Mobile UI for ecommerce app with segmented button with 3 beverage size options*

A single select segmented button for choosing beverage size

### Multi-select

Use a multi-select segmented button to select or sort from two to five options. Unlike single-select, selection is not required and a user may concurrently select anywhere from all to none of the options.

For example, multi-select segmented buttons can be used to filter by price range when searching for a restaurant.

*Illustration: Mobile UI for ecommerce app with multi-select segmented button with 4 price range options*

A multi-select segmented button for filtering restaurant search options

### Placement

Segmented buttons should have adequate   margins  Margins are the spaces between the edge of a nested element and its parent element, such as the space between a button's label text and the edge of its container.   More on margins   from the edge of the viewport or frame.

On larger screens, set a maximum padding for all button segments so the set doesn't fill the screen.

*Illustration: Mobile UI with 2-segment segmented button and 4-segment segmented button each with same margins to the viewport edge.*

**Do**

Allow adequate space for margins. The button container shouldn’t reach the edge of the viewport.

*Illustration: Game store UI with a segmented button the proper width*

**Do**

Set a maximum padding within the segments to ensure usability on larger screens

*Illustration: Game store UI with a segmented button improperly spanning the entire width of the screen*

**Don’t**

Don’t allow segmented buttons to span the full width of larger screens or panes. This can leave too much padding on either side of the segment label, making the button less usable.

Segmented buttons can be placed on other components, such as   bottom sheets  Bottom sheets show secondary content anchored to the bottom of the screen.   More on bottom sheets   or   full-screen dialogs  Full-screen dialogs fill the entire screen, displaying actions that require a series of tasks to complete. They're often used for creating a calendar entry.  .

*Illustration: Mobile UI with segmented button in bottom sheet*

A segmented button can be placed on a bottom sheet

### Behavior

When using both icons and label text in segmented buttons, the icon label is replaced by the checkmark icon when the segment is selected.

*Illustration: Segmented button with icon and text labels with checkmark icon in selected segment*

Icons become checkmarks when selected in buttons that also use label text
