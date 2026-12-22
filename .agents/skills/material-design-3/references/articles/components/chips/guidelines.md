# Chips — Guidelines

[Official article](https://m3.material.io/components/chips/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-12-22.

## Expressive chips

### Usage

| User intent | Control | Example |
| --- | --- | --- |
| Narrow a collection or set a filter value | Filter chip | Choose a category above results |
| Manage an item already entered | Input chip | Edit or remove a recipient |
| Start an action or accept a suggestion | Extra-small square button, outlined or elevated | Open a suggested item |

The Expressive update keeps filter and input chips. Check [Overview](overview.md) for the earlier variants. Use context and familiar interaction cues so people can recognize what each chip does.

### Filter chips

Place filters near the content they affect. Keep the selection model consistent within a group. Use single selection for mutually exclusive options and multiple selection for independent filters. Show selection through the shape and color change. A leading check can reinforce selection.

- A single-action drop-down chip opens its menu from the entire surface. A trailing arrow indicates the menu. Show the active value in the label when appropriate.
- If the body toggles a filter and the trailing icon opens a menu or removes the filter, provide distinct targets and focus stops. Avoid assigning two actions to the same hit area.
- Prefer the standard outline on a stable background. An elevated filter can maintain separation over imagery or changing content.

### Input chips

Turn a completed entry into a compact item in the input area. The body can support editing, showing details or moving the item. Provide a trailing removal control for removable input, keeping it distinct from the body action. A leading avatar can identify a person. People chips keep the fully rounded shape across selection states.

### Anatomy & layout

- Use a short, single-line label. Aim for 20 characters or fewer and truncate when space runs out. Put meaningful information first.
- Use a leading icon or avatar when it helps identify the item. Keep menu and removal icons at the trailing edge, respecting the reading direction.
- Follow the [variant diagrams](specs.md) for each exposed edge. Leave 4dp between adjacent elements within the container and at least 8dp between chips.
- Keep two-action chips at least 88dp wide and provide non-overlapping 48dp targets for each action, extending beyond the visible container as needed.
- Let a group wrap or scroll horizontally. For a scrolling row, provide access to the complete set using the [reflow or menu patterns](accessibility.md). Keep labels legible at larger text scales.

## Baseline chips

The examples below document the earlier four-variant set. The Expressive sections above supersede its action variants, corner shapes and selection visuals.

*Illustration: 4 chip variants: Assist, filter, input, and suggestion.*

There are four variants of chips: Assist, filter, input, and suggestion

### Usage

Chips help people enter information, make selections, filter content, or trigger actions. They're best used to help people accomplish their current task faster and easier.

*Illustration: 3 assist chips in restaurant review app.*

Chips appear as a group of interactive elements

#### Chips aren’t buttons

Chips and   buttons  Buttons let people take action and make choices with one tap.   More on buttons   are similar. They both provide visual cues to prompt people to take actions and make selections.

While buttons appear consistently and with familiar calls to action, chips are dynamic to the situation, and appear as a group of interactive elements.

Use chips to enhance a person's current journey and encourage action. Use buttons to progress them through the product and for significant actions.

*Illustration: Chips used for “Reserve a table” and “Order delivery” in a restaurant app.*

**Do**

Use chips to present contextual, supplemental options

*Illustration: Chips used for Save and Cancel actions in a dialog.*

**Don’t**

Avoid replacing major actions with chips. Actions that progress people to the next or previous step should always be displayed as buttons.

Chips should dynamically offer various actions depending on the current task, whereas a button should be a persistent fixture of a layout.

Chips represent forking paths for a current task, while buttons represent linear steps.

*Illustration: Button labeled “Save task” in a task management app.*

**Do**

Use buttons for the final step in a task

*Illustration: Chip labeled “Save task” in a task management app.*

**Don’t**

Avoid using chips to finish or progress a task

Multiple chips should appear together in a set, whereas there should be no more than 3 buttons in a single arrangement.

Chip sets can be scrolled horizontally.

*Illustration: Multiple chips in event reminder.*

**Do**

Chips can be scrolled horizontally

*Illustration: Single chip in event reminder.*

**Don’t**

Don’t display a single chip by itself. Chips should appear in a set.

#### Variants

Choose the chip variant based on its purpose and author.

Does the chip represent an action (assist chip) or filter results (filter chip)?

Is its content generated by the product (suggestion chip), or by the person using the product (input chip)?

*Illustration: 4 chip variants.*

There are four chip variants:

- Assist

- Filter

- Input

- Suggestion

| Purpose | Chip variant | Rationale | Example |
| --- | --- | --- | --- |
| Action | Assist chip | Assist chips represent smart or automated actions that can span multiple apps | Add to calendar action |
| Filter | Filter chip | Filter chips represent filters for a collection | Platform selector on material.io/components |
| Information, user-authored | Input chip | Input chips represent discrete pieces of information entered by a person | Gmail contact in the To field |
| Information, product-authored | Suggestion chip | Suggestion chips help narrow a person’s intent by presenting dynamically-generated suggestions | Suggested chat response |

### Anatomy

*Illustration: Diagram of 4 elements of a chip.*

- Container

- Label text

- Leading icon or image (optional)

- Trailing icon (required for input chips, optional for filter chips)

#### Container

Baseline chips use 8dp corners.

*Illustration: Diagram of rounded corner of chip container.*

Chips have rounded corners

Shadows & elevation

Chip containers can be elevated if placed on top of an image or dynamic background.

*Illustration: 3 elevated assist chips above image of restaurant photograph.*

When on complicated backgrounds, chip containers can be elevated

*Illustration: 3 variants of chips in an outlined style.*

**Do**

Use an outline to define the edge of the chip's container on regular backgrounds

*Illustration: 3 variants of chips in an elevated style above restaurant photograph.*

**Do**

Chips may use elevation when placed on an image

*Illustration: 4 elevated chips above blank background.*

**Don’t**

Chips shouldn't be elevated when placed directly on the page

*Illustration: Elevated chip in pressed state.*

**Don’t**

Avoid using elevation to indicate a chip's pressed state. Instead, use the visual ripple effect.

#### Label text

Chip label text should be 20 characters or fewer, and have the same typography style as   buttons  Buttons let people take action and make choices with one tap.   More on buttons  .

Chip labels should remain brief for the limited space available. Skip conventional grammar rules, such as articles (take "a" walk), to save space.

*Illustration: Filter chip in maps app labeled “Walking.”*

**Do**

Keep chip labels short

*Illustration: Filter chip in maps app labeled “Walking navigation session."*

**Don’t**

Avoid chip labels longer than 20 characters

#### Leading icon or image (optional)

Chips can contain a leading icon, logo, or circular image. Use a system icon to help identify a chip's category.

*Illustration: 2 input chips, 1 with a leading circular avatar and the other with a leading icon.*

Chips can contain a logo, icon, or circular image

The leading icon color for unselected chips can be customized through theming. While the default   color role  Color roles are assigned to UI elements based on emphasis, container type, and relationship with other elements. This ensures proper contrast and usage in any color scheme.   More on color roles   is primary, the on surface variant color role is a good alternative when the icon style requires less emphasis.

*Illustration: 2 screens of a restaurant page with chips labeled "Add photos" and "Add dishes." The leading icons are purple in 1, grey in the other.*

Primary color (left) and on surface variant color (right)

Leading circular images are sized larger than leading icons to provide more space for detail. Icons are designed to be legible at small sizes.

See the Specs tab for precise measurement values.

*Illustration: 2 input chips, 1 with a 24dp leading avatar and the other with an 18dp leading icon.*

Leading images, such as avatars, are sized larger than leading icons or logos

#### Trailing icon (optional, input and filter chips only)

The trailing icon is present for input and   filter chips  Filter chips use tags or descriptive words to filter content. They can be a good alternative to toggle buttons or checkboxes.  .

On input chips, it's required and must be used to remove the chip. On filter chips, it's optional, and can be used to open a menu or remove the chip.

Secondary actions (such as a trailing icon button for Remove) must have a 48x48dp interaction target that doesn’t interfere with the chip's primary action (such as Edit or Drag). To achieve this, apply a minimum width of 88dp to the chip, or 42dp to the label text.

*Illustration: A chip with 88dp min width has 2 touch targets of 48x48dp.*

Interaction targets for actions like Edit or Close have a size of 48x48. This can be achieved by setting the minimum container width to 88dp.

### Assist chips

Assist chips represent smart or automated actions that can span multiple apps, such as opening a calendar event from the home screen. Assist chips function as though the person asked an assistant to complete the action. They should appear dynamically and contextually in a UI.

An alternative to assist chips are   buttons  Buttons let people take action and make choices with one tap.   More on buttons  , which should appear persistently and consistently.

*Illustration: 2 assist chips labeled “Add to my itinerary” and “12 mins from hotel” on map screen about Los Cantantes.*

The text in most assist chips begins with a short verb, like Get or Add

*Illustration: 2 assist chips labeled “Event location” and “Chat” on phone lock screen.*

An assist chip can surface supplemental information like a calendar event, as well as provide contextual actions

*Illustration: Assist chip transformed into time picker with radio buttons.*

During an interaction, assist chips can transform into modals, transition into full-screen views of new content, or readjust to display more results inline

Assist chips can trigger an action or show progress and confirmation.

Write assist chips like buttons: start with a verb. Adjust text dynamically if the state changes, like Save to Saved.

*Illustration: 3 assist chips labeled “Mail,” ”Messenger”, and “Video Chat” on a travel article.*

Tapping an assist chip triggers a contextual action

*Illustration: Assist chip showing confirmation upon selection.*

Assist chips can show progress and confirmation feedback

Assist chips are displayed after primary content, such as below a   card  Cards display content and actions about a single subject.   More on cards   or persistently at the bottom of a screen.

*Illustration: 3 assist chips labeled “Turn on lights”, “Set alarm”, and "Close Blinds" on Welcome Home screen.*

Assist chips should be shown underneath primary content

### Filter chips

Filter chips use tags or descriptive words to filter content. They can be a good alternative to   segmented buttons  Segmented buttons help people select options, switch views, or sort elements.   More on segmented buttons   or   checkboxes  Checkboxes let users select one or more items from a list, or turn an item on or off.   More on checkboxes   when viewing a list or search results.

Tapping on a filter chip activates it and appends a leading checkmark icon to the starting edge of the chip label.

Write filter chips with nouns that describe the category to include in the results. Avoid negative phrases like Exclude images.

*Illustration: 4 filter chips labeled “Docs” “Slides” “Sheets” and “Images” with “Slides” and “Sheets” selected*

Filter chips rely on tags or descriptive words to filter content

*Illustration: 5 filter chips representing popular electronics categories in a shopping app. The chip “Game consoles” is selected.*

Filter chips in a shopping app

*Illustration: 6 filter chips representing apartment amenities in a real estate app. 2 of the chips are selected.*

Filter chips in a real estate app

Tap a chip to select it. Multiple chips can be selected or unselected.

*Illustration: 6 filter chips representing apartment amenities in a real estate app. 3 selected chips include checkmarks while 3 don’t.*

An icon can be added to indicate when a filter chip is selected

*Illustration: 3 amenities chips are selected, and 2 neighborhoods.*

Filter chip suggestions can dynamically change as a person starts to select filters

Alternatively, a single chip can be selected. This offers an alternative to   segmented buttons  Segmented buttons help people select options, switch views, or sort elements.   More on segmented buttons  ,   radio buttons  Radio buttons let people select one option from a set of options.   More on radio buttons  , or single select   menus  Menus display a list of choices on a temporary surface.   More on menus  .

However, avoid mixing chip set behaviors. All chip sets on a page should be either single-select or multi-select.

*Illustration: filter chips labeled “Extra soft”, “Soft”, “Medium”, and “Hard” First, the “Extra soft” chip is selected, then it unselects as the “Medium” chip is selected.*

Filter chips can be set so that selecting a single chip automatically deselects all other chips in the set

In   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   and   expanded breakpoints  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints  , filter chips may contain a trailing icon to directly remove the chip or open a menu of options.

In   compact windows  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  , the trailing icon's target area is too small to be accessible on its own. However, if the whole chip can be selected to accomplish the action, the chip is likely still accessible.

*Illustration: Filter chip with trailing remove icon.*

The remove icon helps users remove the filter

*Illustration: Filter chip with trailing menu icon.*

Filter chips can open a menu for more filtering options

When combined with a   menu  Menus display a list of choices on a temporary surface.   More on menus  , the filter chip opens a list of selectable options.

*Illustration: In a trail selector mobile app, a person selects the whole chip to change the menu selection from Walking to Cycling.*

**Caution**

In compact windows, make sure the whole chip opens the menu. Otherwise, the target area is likely too small to be accessible.

Filter chips can be used with other components, such as   search  Search lets people enter a keyword or phrase to get relevant information.   More on search   fields and   sheets  Side sheets show secondary content anchored to the side of the screen.   More on side sheets  .

*Illustration: 4 filter chips below search field*

Filter chips can be shown underneath a search field

*Illustration: Filter chips used as tags in a side sheet on a file application.*

Use a side sheet to organize many filter chips

*Illustration: 6 filter chips wrapping to 2 rows*

Filter chips can wrap to a new row. If there are more than two rows, consider using horizontal scrolling to access them all.

*Illustration: 4 filter chips with right-most chip partly offscreen, indicating the chips are horizontally scrollable*

Filter chips can scroll horizontally to show many options

*Illustration: Single filter chip option beneath the header “Category”*

**Don’t**

Filter chips should not present only a single option

### Input chips

Input chips represent discrete pieces of information entered by a person, such as Gmail contacts or filter options within a   search  Search lets people enter a keyword or phrase to get relevant information.   More on search   field.

They enable user input and verify that input by converting text into chips.

*Illustration: Contacts transformed into 2 input chips in a draft event invite*

Input chips transform text based on a person's input

Input chips can support editing to change their contents, such as correcting an email address. In edit mode, the chip reverts back to a text string. Editing can be triggered by interacting with the chip, either by selecting it or by a second interaction after selection.

*Illustration: Contact transformed into input chip in the “To” filed of an email draft.*

Input chips converted from email addresses are editable

*Illustration: Animation showing selection of chip with backspace key.*

Using the backspace key with the cursor before a chip selects the entire chip. The chip can then be deleted when the user taps the backspace key again.

A single field can contain multiple   input chips  Input chips represent discrete pieces of information entered by a user, such as Gmail contacts or filter options within a search field.  . These chips can be reordered or moved into other fields.

*Illustration: 2 input chips in the “To” field of an email draft*

Multiple input chips in one field

*Illustration: 1 input chip moved from the “To” field to the “CC” field of an email draft*

Input chips being moved from one field to another

Input chips can expand to show more information or options. A container transform transition pattern is used to reveal additional content.

*Illustration: Contact input chip expands to show multiple email addresses for that contact*

Input chips can expand

#### Placement

Input chips can be integrated with other components.

They can appear:

- Inline with the cursor in a text field

- In a stacked list

- In a list that can be horizontally scrolled

*Illustration: 4 input chips wrapping to 2 rows.*

Input chips can wrap to a new row if all chips need to be visible

*Illustration: 3 input chips horizontally scrolling.*

Input chips can scroll horizontally

#### Icons & images

The leading icon of input chips can be an icon, logo, or circular image.

*Illustration: 2 input chips, 1 with leading thumbnail, 1 with leading icon.*

Input chips can contain an icon, logo, or circular image

The trailing icon is always aligned to the end side of the container. It’s placed:

- On the right for left-to-right (LTR) languages, such as English

- On the left for right-to-left (RTL) languages, such as Farsi

*Illustration: 2 input chips with trailing icons following the label text.*

Input chips can be a more flexible way to filter search results, compared to filter chips

*Illustration: 3 input chips with trailing icons following the label text.*

Input chips make it easier to add and remove contacts

*Illustration: Animation of overflowed chips in a text field.*

Overflowed chips in a text field should follow the same behavior as regular text. An unfocused text field with overflowed content should display the beginning of the input. Tapping the field snaps the user to the end of the input with the cursor and keyboard active.

### Suggestion chips

Suggestion chips help narrow a user’s intent by presenting dynamically generated suggestions, such as possible responses or search filters.

Write suggestion chips as nouns or short phrases, depending on context. Avoid exceeding 20 characters when possible.

*Illustration: 3 suggestion chips offering ID options in a photo-recognition app.*

The text labels within suggestion chips are most often nouns or short phrases

*Illustration: 3 suggestion chips with automated reply options in a chat app.*

Suggestion chips can offer quick-reply options in a chat or email app

*Illustration: 2 suggestion chips with search options “What song is this?” and “What are the lyrics?”*

A suggestion chip can help the user start a search

#### Placement

When displaying multiple chips together, place them inline as a row of options, not listed vertically. Overflowing chips should break to the next line.

If the field is only one row high, chip sets can scroll horizontally instead.

Keep an 8dp minimum space between chips. Chips must also have a minimum 48dp target size, regardless of placement or density. If required, the target can extend beyond the visible container of the chip.

Text labels for chips should be concise. Chip labels will truncate when in a wrapped layout, and when they are wider than the full width of the window.

*Illustration: Diagram of margins between a set of chips.*

- Margins between chips

- Margin between each line
