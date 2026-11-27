# Side sheets — Guidelines

[Official article](https://m3.material.io/components/side-sheets/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Side by side comparison of a standard and a modal side sheet.*

- Standard side sheet

- Modal side sheet

### Usage

Standard side sheets  Standard side sheets display content without blocking access to the screen’s primary content, such as an audio player at the side of a music app. They're often used in medium and expanded breakpoints like tablet or desktop.   are supplementary surfaces used mostly in   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   to   expanded breakpoints,  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints   like tablet and desktop. They provide a consistent and predictable surface for contextual actions and information.

Standard side sheets display content that complements the screen’s primary content. They remain visible while people interact with primary content.

Common uses include:

- Displaying a list of actions that affect the screen’s primary content, such as filters

- Displaying supplemental content and features

*Illustration: Standard side sheet showing supplementary information about a photo.*

Information about a photo in a standard side sheet

Modal side sheets  Modal side sheets appear in front of app content, disabling all other app functionality when they appear, and remaining on screen until confirmed, dismissed, or a required action has been taken. They're often used in compact breakpoints, like mobile, due to limited screen size.   are preferred in   compact breakpoints  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  , like mobile, due to limited screen size.

They can display the same kinds of content as standard side sheets, but must be dismissed in order to interact with the underlying content.

*Illustration: Modal side sheet showing filter controls.*

Modal side sheet with filter controls

Side sheets have a fixed width and typically span the height of the screen.

Their dimensions depend on how the app’s   layout  Layout is the visual arrangement of elements on the screen.   More on layout   is subdivided into UI regions.

*Illustration: A modal sheet at the right of a screen, with the correct inset.*

**Do**

Place side sheets along the edge of the screen, usually on the right side to avoid interference with any navigational components on the left edge. They can be slightly inset by 16dp.

*Illustration: A modal side sheet at the right of the screen with the wrong inset.*

**Don’t**

Don’t inset a side sheet from the screen edges far beyond the recommended margin. This makes the sheet’s position and scroll behavior unclear, while obscuring primary content.

### Anatomy

*Illustration: 4 elements of a standard side sheet.*

- Divider (optional)

- Headline

- Container

- Close icon button

*Illustration: 7 elements of a modal side sheet.*

- Back icon button (optional)

- Headline

- Container

- Close icon button

- Divider (optional)

- Action buttons (optional)

- Scrim

#### Container

Side sheet containers hold all side sheet elements. Their size is determined by the space those elements occupy.

The container is the only required element of a side sheet.

*Illustration: A modal side sheet’s container.*

- Container

#### Back icon button (optional)

Icon buttons  Icon buttons help people take minor actions with one tap.   More on icon buttons   can provide ways to exit a side sheet or move to a different experience.

Because the primary content behind or beside a side sheet is always visible, it’s important to provide affordances for leaving a side sheet and returning to the primary content.

*Illustration: Back icon button on the upper left of a modal side sheet.*

- Back icon button

#### Close icon button (optional)

A close affordance provides a consistent method for dismissing a side sheet.

A close icon button is highly recommended, increases   accessibility  Accessible design makes products usable for people with all kinds of abilities.   More on accessibility  , and makes   focused  A focused state communicates when a user has highlighted an element, using an input method such as a keyboard or voice.   More on focused state   side sheets easier to close.

*Illustration: Close icon button on the upper right of a modal side sheet.*

- Close icon button

#### Action buttons (optional)

Buttons  Buttons let people take action and make choices with one tap.   More on buttons   represent actions available from a side sheet. Examples: Save, Edit, Download

Use   elevation  Elevation is the distance between two surfaces on the z-axis   More on elevation  , fill, and   tone  Tone is how light or dark a color appears. Tone is sometimes also referred to as luminance.   More on hue, chroma, and tone   to call attention to specific actions.

*Illustration: Save and cancel buttons at the bottom of a modal side sheet.*

- Action buttons

#### Divider (optional)

Dividers  Dividers are thin lines that group content in lists or other containers.   More on dividers   can separate different kinds of content and create distinct regions in a side sheet.

Use a divider to separate:

- Action buttons from content

- User-generated content from system-generated content

*Illustration: Horizontal divider on a modal side sheet.*

- Divider

#### Content (optional)

Side sheets can display a wide variety of content and   layouts  Layout is the visual arrangement of elements on the screen.   More on layout  , ranging from a   list  Lists are continuous, vertical indexes of text and images.   More on lists   of actions to supplemental content in a tabular layout.

*Illustration: 2 side sheets with different content displayed side by side.*

Form controls shown in a side sheet for app settings

*Illustration: As a small screen changes to a larger size the modal side sheet transitions to a standard side sheet.*

Modal side sheets on smaller screens can transition to standard side sheets at larger screen sizes

### Adaptive design

Side sheets have a default width, but can be resized depending on the needs of the   layout  Layout is the visual arrangement of elements on the screen.   More on layout  .

When a   standard side sheet  Standard side sheets display content without blocking access to the screen’s primary content, such as an audio player at the side of a music app. They're often used in medium and expanded breakpoints like tablet or desktop.   opens, the body area shrinks to accommodate the sheet’s width while maintaining a   margin  Margins are the spaces between the edge of a nested element and its parent element, such as the space between a button's label text and the edge of its container.   More on margins   on the body’s trailing edge.

*Illustration: Body area of a screen adjusts to accommodate entrance and exit of side sheet.*

Entrance of standard side sheets will cause the body area to adjust and accommodate the new content

#### RTL language support

In right-to-left (RTL) languages, side sheets should appear on the left edge of the window with all elements reversed.

*Illustration: Side sheet along the left edge of a screen. All buttons and icons are reversed.*

Side sheet elements are reversed in RTL languages

### Behavior

Side sheets can vertically scroll independent of the rest of the UI.

This allows their scroll position and content to persist while the page is scrolled, and vice versa.

Side sheets cannot scroll horizontally.

*Illustration: Animation showing a side sheet being scrolled vertically to view all the options.*

**Do**

Side sheets can vertically scroll internally when their content exceeds the screen height

*Illustration: A side sheet appears to scroll horizontally.*

**Don’t**

Don’t allow horizontal scrolling or lay out the side sheet in a way that suggests horizontal scrolling. A side sheet’s narrow width leaves limited space to fully view items.

#### Predictive back

On Android, a   gesture  Gestures are all the ways people interact with UI elements using touch.   More on gestures   called predictive back allows a person to swipe left or right on the side sheet.

When predictive back is used:

- The side sheet detaches from the top and bottom edges of the screen to signal it will close

- The previous screen is revealed in a preview

- The side sheet and its content always scales in the direction of the gesture

Find a list of compatible components

*Illustration: Swiping to go back shows a preview of the previous screen.*

Preview of the result of the gestures: release to commit, fling to commit, and cancel
