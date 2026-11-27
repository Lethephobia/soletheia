# Snackbar — Guidelines

[Official article](https://m3.material.io/components/snackbar/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Snackbar at the bottom of a mobile device.*

### Usage

Snackbars inform users of a process that an app has performed or will perform. They appear temporarily, towards the bottom of the screen.

They shouldn't interrupt the user experience. People can browse the page content without being required to interact with the snackbar.

Frequency
Only one snackbar may be displayed at a time.

Actions
A snackbar can contain a single action. "Dismiss" or "cancel" actions are optional.

*Illustration: Snackbar showing 'Email archived' text with an 'Undo' text button.*

#### Similar components

Dialogs  Dialogs provide important prompts in a user flow.   More on dialogs   are also designed to show important messages.

Choose the right component based on the importance of the message. This component messaging strategy can help avoid overusing snackbars.

*Illustration: Dialog on a phone requiring the user to sign in to continue. Dismissing prevents them from progressing.*

Dialogs require immediate action

When to use snackbars
Snackbars communicate messages that are minimally interruptive and don’t require user action.

| Component | Priority | User action |
| --- | --- | --- |
| Snackbar | Low priority | Optional: Snackbars disappear automatically |
| Dialog | High priority | Required: Dialogs block app usage until the user takes a dialog action or exits the dialog (if available) |

#### Accessibility requirements for web

On web, auto-dismissing snackbars are inaccessible for people with low vision or who require additional time to perceive information. This can be solved in 2 ways:

##### 1. Add inline feedback

Information in auto-dismissing snackbars must also be communicated using another accessible method inline or near the action that triggered the snackbar.

For example, update the label on a "Save"   button  Buttons let people take action and make choices with one tap.   More on buttons   to “Saved”, and trigger an auto-dismissing snackbar that communicates the same message.

##### 2. Make the snackbar actionable

Alternatively, add actions to the snackbar so it doesn't dismiss until acted on.

*Illustration: A button labelled "Save" changes to "Saved" after a moment. A snackbar confirms all changes are saved.*

Also communicate snackbar information near the action that triggered the snackbar

### Anatomy

*Illustration: 4 elements of a snackbar.*

- Container

- Supporting text

- Action (optional)

- Close button (optional)

#### Text label

Snackbars contain a text label that directly relates to the process being performed. In   compact breakpoints  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  , the text label can contain up to two lines of text.

*Illustration: Snackbar on a mobile device reading: "Saved in Vacation album".*

Text labels are short, clear updates on processes that have been performed

*Illustration: Snackbar on mobile with one line of content.*

**Do**

Keep the snackbar text label to one line long when possible

*Illustration: Snackbar on mobile with two lines of content.*

**Do**

On mobile, the text label can be up to two lines long

*Illustration: Snackbar on mobile with an icon and one line of content.*

**Caution**

Avoid adding icons to snackbars. If your message needs an icon, consider using a different component such as a dialog.

*Illustration: Snackbar on mobile with bolded and hyperlinked words.*

**Don’t**

Avoid using stylized text or inline links in snackbars; they can add unwanted complexity. If your message needs a link, add a button instead, or use a different component.

#### Container

Snackbars are displayed in rectangular containers with a grey background. Containers should be completely opaque, so that text labels remain legible.

*Illustration: Snackbar showing a light text label on a black color container.*

Snackbar containers use a solid background color with a shadow to stand out against content

*Illustration: A snackbar with button text the same color as supporting text.*

**Don’t**

The text label shouldn’t share the same color as the text button

*Illustration: A snackbar with the action in elevated style.*

**Don’t**

Don’t use a filled or elevated button in a snackbar, as it draws too much attention

*Illustration: An extended snackbar on tablet with a long text label.*

**Do**

In wide layouts, extend the container width to accommodate longer text labels

*Illustration: Snackbar with a slightly transparent container and a clearly visible text label.*

**Caution**

An app can apply slight transparency to the container background, as long as text remains clearly legible

**Don’t**

Avoid significantly altering the shape of a snackbar container

#### Action

Snackbars can display a single text button that lets users take action on a process performed by the app. Snackbars shouldn’t be the only way to access a core use case, to make an app usable.

*Illustration: A snackbar container with rounded corners.*

To distinguish the action from the text label, text buttons should display colored text

*Illustration: Snackbar with a long text button displayed on a third line.*

**Do**

If an action is long, it can be displayed on a third line

*Illustration: Snackbar with a single text button labeled undo.*

**Do**

To allow users to amend choices, display an "Undo" action

*Illustration: Snackbar with a single text button labeled dismiss.*

**Caution**

A dismiss action is unnecessary, as snackbar disappears on their own by default

### Placement

#### At the bottom of a UI

Snackbars should be placed at the bottom of a UI, in front of the main content. In some cases, snackbars can be nudged upwards to avoid overlapping with other UI elements near the bottom, such as   FABs  Floating action buttons (FABs) help people take primary actions.   More on FABs   or   docked toolbars  Docked toolbars (formerly bottom app bars) are placed at the bottom of the page.  .

Avoid placing a snackbar in front of frequently used touch targets or navigation.

*Illustration: Snackbar appearing in front of photo content.*

**Do**

Place a snackbar in front of the main content

*Illustration: Snackbar placed in front of the navigation components.*

**Don’t**

Avoid placing snackbars in front of navigation components

To ensure accessibility for keyboard users on the web, avoid positioning the snackbar in a way that completely obscures actionable elements. Blocking elements makes it difficult to know what is being focused and selected.

*Illustration: Thin snackbar in front of a focused element that is still visible.*

**Do**

Adjust the size of the snackbar to avoid blocking elements in focus

*Illustration: Larger snackbar that is obscuring a focused element.*

**Don’t**

Don’t let the snackbar fully cover elements in focus

Snackbars can span the entire width of the screen only when a UI does not use persistent navigation components like app bars or   navigation bars  Navigation bars let people switch between UI views on smaller devices.   More on navigation bars  .

Snackbars that span the entire width of a UI can push up   FABs  Floating action buttons (FABs) help people take primary actions.   More on FABs   when they appear.

*Illustration: Snackbar spanning the width of a mobile device is placed in front of the navigation components and FAB.*

exclamation Caution Snackbars can span the entire width of a UI. However, they should not appear in front of navigation or other important UI elements like floating action buttons.

Snackbars and floating action buttons (FABs)

Snackbars should appear above   FABs  Floating action buttons (FABs) help people take primary actions.   More on FABs  .

*Illustration: Snackbar placed above a FAB on a mobile device.*

Snackbar above a FAB

*Illustration: Snackbar placed in front of a FAB on a mobile device.*

**Don’t**

Don’t place a snackbar in front of a FAB

*Illustration: Snackbar placed behind a FAB on a mobile device.*

**Don’t**

Don’t place a snackbar behind a FAB

### Responsive layout

#### Compact breakpoint

In   compact breakpoints  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  , snackbars should expand vertically from 48dp to 64dp to accommodate one or two lines of text, while maintaining a fixed distance from the leading, trailing, and bottom edges of the screen.

*Illustration: Snackbar with its label text extending to the second line and maintaining fixed distance from the edges of a mobile device.*

#### Medium & expanded breakpoints

On   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   and   expanded breakpoints  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints  , like tablet and desktop, snackbars should scale horizontally to accommodate longer text strings, keeping in mind that the ideal line length for text is typically between 40-60 characters.

Snackbars use a flexible distance from the trailing edge of the screen. Whenever possible, snackbars on medium and large displays should aim for a single line of text with an optional   button  Buttons let people take action and make choices with one tap.   More on buttons  .

*Illustration: A horizontally expanded snackbar placed at the bottom of screen on a medium-size device.*

In wider   layouts  Layout is the visual arrangement of elements on the screen.   More on layout  , snackbars can be left-aligned or center-aligned if they are consistently placed on the same spot at the bottom of the screen.

*Illustration: A left-aligned snackbar placed at the bottom of screen on a medium-size device.*

Left-aligned snackbar

*Illustration: A center-aligned snackbar placed at the bottom of screen on a medium-size device.*

Center-aligned snackbar

*Illustration: Snackbar displayed at the left edge of the screen, near the bottom, on a medium-sized device.*

**Don’t**

Don’t place snackbars flush to one edge of the layout

*Illustration: 2 snackbars placed side-by-side at the bottom of the screen on a medium-size device.*

**Don’t**

Don’t place consecutive snackbars side by side or next to one another

### Behavior

#### Appearing and disappearing

Snackbars appear without warning, but they don’t block users from interacting with page content.

Snackbars without actions can auto-dismiss after 4–10 seconds, depending on platform. Avoid using auto-dismissing snackbars on web unless there's also inline feedback.

*Illustration: Snackbar without an action button appearing and disappearing within 4 seconds from the screen of a mobile device.*

Snackbars with actions should remain on the screen until the user takes an action on the snackbar, or dismisses it.

*Illustration: Snackbars with actions should remain on the screen until the user takes an action on the snackbar, or dismisses it.*

#### Consecutive snackbars

Consecutive snackbars must appear one at a time.

Snackbars without actions appear and disappear automatically, while those with actions remain on screen until dismissed. However, a snackbar with updated information can immediately replace an outdated snackbar.

*Illustration: Two snackbars appear sequentially on a mobile device. The first includes an action button.*

*Illustration: 2 snackbars appear sequentially on a mobile device and are stacked on top of one another. The first includes an action button.*

**Don’t**

Don’t stack snackbars on top of one another

*Illustration: FAB's position is displaced when a snackbar enters the screen of a mobile device.*

**Don’t**

Don’t animate other components along with snackbar animations, such as the floating action button
