# Time pickers — Guidelines

[Official article](https://m3.material.io/components/time-pickers/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Full-scale presentation of three time picker variants: scroll, input, and dial.*

Use the time picker that best complements the available space and existing interaction patterns:

- Scroll time picker

- Input time picker

- Dial input picker

### Usage

Time pickers are used to enter a specific time value, usually hours and minutes. They can be placed inline with other content, on surfaces like   bottom sheets  Bottom sheets show secondary content anchored to the bottom of the screen.   More on bottom sheets  ,   side sheets  Side sheets show secondary content anchored to the side of the screen.   More on side sheets  ,   menus  Menus display a list of choices on a temporary surface.   More on menus  , or in modal   dialogs  Dialogs provide important prompts in a user flow.   More on dialogs  . Whenever possible, place time pickers inline so surrounding content remains visible.

Time pickers can be used for a wide range of use cases, like:

- Setting an alarm

- Scheduling a meeting

- Choosing a time range

There are three time pickers: scroll, input, and dial.

*Illustration: Scroll time picker setting an alert with an option for recurring alert and additional fields for day of week and AM or PM.*

A scroll time picker can be used inline to set an alert

#### Scroll time picker

The scroll time picker is a compact way to select time. It’s best placed inline with other content, but can also be used on surfaces like a sheet, menu, or modal dialog.

Use scroll time pickers instead of dial pickers when you want people to see surrounding content.

Scroll time pickers can toggle to input time pickers.

*Illustration: Scroll time picker for a 12-hour clock, with AM/PM selector visible.*

A scroll time picker for a 12-hour clock, with AM/PM selector visible

#### Input time picker

The input time picker uses keyboard entry to input time. Similar to scroll time picker, it can be used inline or modal, on any kind of surface.

Both the dial and scroll time pickers are built to toggle to input time pickers to ensure accessible time entry.

*Illustration: Input time picker for a 12-hour clock with the hour field active and highlighted and AM/PM selector visible.*

Input selector for a 12-hour clock, with AM/PM selector

#### Dial time picker

Dial time pickers are the most engaging way to select time, but they take up the most space, and are only available in modal dialogs, not inline.

Avoid using dial time pickers for granular time selection, such as milliseconds for a stopwatch application.

Dial time pickers can toggle to input time pickers.

*Illustration: Dial time picker for a 12-hour clock with hour 7 selected.*

When using a 12-hour clock for dial select, numbers only appear in the outer ring

#### Toggling to input selector

The input selector can be toggled from either the dial or scroll selector using the keyboard icon button.

Toggle back to dial picker with a clock icon. Toggle back to scroll picker with a swipe icon.

*Illustration: Dial time picker with keyboard icon button for toggling to input.*

Selecting the keyboard icon switches to direct input. Selecting the dial icon switches back to dial input.

#### 24-hour time selection

The time picker should auto-adjust to 24-hour time settings, removing the AM and PM buttons, and adding the inner dial. For dial picker, time moves from 0-11 on the outer dial, switches to 12-23 on the inner dial, and returns to 00 on the outer dial for the 24th hour.

*Illustration: Time picker with scroll input, with the hour field set to 18 and the minute field set to 30.*

24-hour scroll and input time pickers have no AM and PM buttons

*Illustration: Time picker with dial input selecting hour 20. Hours 0–11 use an outer dial, while hours 13–24 use an inner dial.*

24-hour dial time picker has no AM and PM buttons, and has an inner dial

#### Alternate time selection components

Only use time pickers when any time can be chosen, down to the minute. If people only need to choose from preset times or intervals, consider using a simpler, smaller component like a   button group  Button groups organize buttons and add interactions between them.   More on button groups  ,   menu  Menus display a list of choices on a temporary surface.   More on menus  , or   combo box  Combo boxes combine a text field and a menu to quickly enter text and make a selection.  .

*Illustration: Button groups listing multiple reservation times, with some missing.*

**Do**

Use button groups when certain time options are unavailable

*Illustration: A calendar app showing multiple times for a meeting, in 15-minute increments.*

**Do**

Use menus or combo boxes when time options are limited and part of a range

### Customization

#### Text & containers

Typography can be customized for more expressive time selection experiences, such as stretching, narrowing, and rounding the text.

When using narrower and larger typography, use taller scroll field heights so the surrounding options are at least half-visible.

*Illustration: Scroll time picker with large, bold, and narrow numerals.*

Adjust scroll field container height when increasing size of typography

#### Color

When customizing color, make sure both active and inactive values maintain the required   contrast ratio  Contrast ratios represent how different one color is from another color, commonly written as 1:1 or 21:1. The greater the difference is between the two numbers in the ratio, the greater the difference in relative luminance between the colors.   More on contrast ratios   with the scroll field background.

*Illustration: Scroll time picker with custom colors applied.*

When customizing color, maintain proper contrast between the numerals and scroll field

#### Container (modal)

When in a modal   dialog  Dialogs provide important prompts in a user flow.   More on dialogs  , the time picker container should always be visible, appearing above other screen elements in front of a scrim.

The container usually isn’t needed when inline with other content.

*Illustration: 2 input time pickers, with and without containers.*

- Input time picker modal (with a container)

- Input time picker inline (without a container)

#### Input toggle button

An   icon button  Icon buttons help people take minor actions with one tap.   More on icon buttons   must be present to toggle from a dial or scroll time picker to an input time picker.

If not using the built-in toggle, make sure a toggle is placed nearby.

*Illustration: Cropped portion of dial selector without keyboard icon, removing path to input selector.*

**Don’t**

Don’t remove the built-in toggle button from dial or scroll time pickers without providing another way to toggle

### Placement

#### Inline

Whenever possible, place time pickers inline with content, rather than as a modal dialog. This makes it much easier for people to reference other content on the page when making their decision.

*Illustration: A UI displaying a scroll time picker for the specific time of an event, surrounded by fields for date and setting time zone.*

Inline time pickers can be shown and hidden to preserve space when not in use

#### Menus

On touch devices, when time pickers can't be placed inline, consider using a scroll time picker in a menu.

*Illustration: Scroll time picker displayed in a menu.*

If inline layout is not possible, use a menu to fully display the time picker

#### Modals

Time pickers can be in modal dialogs above a scrim. However, modals should be used rarely, when the UI is too cluttered for more components.

Dial time pickers are only available in modals.

*Illustration: A modal showing input time picker above a UI filled with fields for event details.*

Modals block all other actions when active, though can save space in a busy UI

### Adaptive design

Scroll and input time pickers can resize to fit the container they’re placed in. Each field should resize evenly.

*Illustration: A calendar app using inline scroll time picker that expands when moving from compact to larger breakpoints.*

Scroll fields should expand in larger panes to allow for larger tap targets

Dial time pickers should swap orientation or variant depending on the   breakpoint  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints   and available vertical space. Avoid adding scrolling to dial time pickers.

For example:

- At larger breakpoints with more space, swap from the vertical to horizontal dial time picker

- When vertical space is reduced, like rotating a phone, swap to the landscape dial picker to avoid scrolling or cutting off the dial

- When vertical space is very limited, or the interface is zoomed in, swap from dial to a scroll or input time picker

*Illustration: A dial time picker in vertical configuration, which is too tall for mobile in landscape mode.*

**Don’t**

Don’t cut off the dial time picker. Instead, swap to horizontal orientation, or to another time picker.

### Behavior

#### Scroll time pickers

Swipe the scroll fields to select a time value. Values snap into place when released.

Tap the inactive value above or below to navigate to it.

The keyboard icon swaps the component to an input time picker.

*Illustration: Scroll time picker with options to swipe and tap, or select the keyboard icon for direct input.*

The scroll time picker supports both scrolling and direct input

#### Dial time pickers

When the dial time picker is opened, the hour field is selected by default. Once hour is selected by dial, the minutes field will activate to then select minutes by dial.

Selecting either field will reactivate the corresponding dial to select another option.

The keyboard icon swaps the component to an input time picker.

*Illustration: Dial time picker with hour field selected, and keyboard icon to access direct input.*

The dial time picker supports both direct and dial input

#### Input time picker

Select a text field to activate the keyboard entry and input a time value.

Errors should appear below the time picker, and highlight the invalid field with an error color scheme.

*Illustration: Input time picker with swiping icon to access scroll selector.*

The swipe icon allows the input selector to switch to scroll selector

#### Modals & motion

When appearing in a modal, time pickers use appearing and disappearing transitions similar to dialogs.

The OK button confirms the selection and closes the modal. The Cancel button, and interacting on the scrim, dismisses the changes and closes the modal.

*Illustration: Time picker enter and exit transitions based on dialogs.*

OK or Cancel closes the modal
