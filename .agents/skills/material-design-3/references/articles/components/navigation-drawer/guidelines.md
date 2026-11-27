# Navigation drawer — Guidelines

[Official article](https://m3.material.io/components/navigation-drawer/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

The navigation drawer is no longer recommended in the Material 3 Expressive update. For those who have updated, use an expanded navigation rail, which has mostly the same functionality of the navigation drawer and adapts better across breakpoints.

*Illustration: Navigation drawer with 4 primary destinations*

### Usage

Navigation drawers provide access to destinations and app functionality, such as switching accounts. They can either be permanently on-screen or opened and closed by a navigation   menu  Menus display a list of choices on a temporary surface.   More on menus   icon. One navigation destination is always active.

Navigation drawers are recommended for:

- Apps with 5 or more top-level destinations

- Apps with 2 or more levels of navigation hierarchy

- Quick navigation between unrelated destinations

- Replacing the navigation rail Navigation rails let people switch between UI views on mid-sized devices. More on navigation rails or navigation bar Navigation bars let people switch between UI views on smaller devices. More on navigation bars on large screens

*Illustration: Navigation drawer with multiple destinations in a mail app.*

check Do Use a navigation drawer for 5 or more primary destinations, or more than 1 level of navigation hierarchy

Avoid using a navigation drawer with other primary navigation components, such as a navigation bar.

Instead, choose a single navigation component based on product requirements and breakpoints:

- Navigation bars Navigation bars let people switch between UI views on smaller devices. More on navigation bars for compact breakpoints Window widths smaller than 600dp, such as a phone in portrait orientation. More on compact breakpoints

- Navigation rails Navigation rails let people switch between UI views on mid-sized devices. More on navigation rails for medium Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation. More on medium breakpoints and expanded breakpoints Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop. More on expanded breakpoints

- Standard navigation drawers for expanded, large Window widths 1200dp to 1599dp, such as desktop. More on large breakpoints and extra-large Window widths 1600dp and larger, such as ultra-wide monitors. More on extra-large breakpoints breakpoints

*Illustration: Standard navigation drawer and navigation bar used together.*

**Caution**

Avoid using two navigation components on the same screen

There are two variants of navigation drawers:

- Standard navigation drawer

- Modal navigation drawer

*Illustration: Standard navigation drawer with destinations in mail app.*

Standard navigation drawer

*Illustration: Modal navigation drawer with destinations and scrim.*

Modal navigation drawer

#### Standard navigation drawer

Standard navigation drawers provide access to drawer destinations and app content for   layouts  Layout is the visual arrangement of elements on the screen.   More on layout   in   expanded  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints  ,   large  Window widths 1200dp to 1599dp, such as desktop.   More on large breakpoints  , and   extra-large  Window widths 1600dp and larger, such as ultra-wide monitors.   More on extra-large breakpoints   breakpoints.

Standard drawers can be permanently visible (best for frequently switching destinations) or opened and closed by tapping a   menu  Menus display a list of choices on a temporary surface.   More on menus   icon (best for focusing more on screen content).

In   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   and   compact breakpoints  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  , use modal drawers instead.

*Illustration: Standard navigation drawer in a mail app with active destination “Inbox” next to app content.*

Standard navigation drawer providing access to drawer destinations next to app content

#### Modal navigation drawer

Modal navigation drawers use a scrim to block interaction with the rest of an app’s content, and don’t affect the screen’s   layout  Layout is the visual arrangement of elements on the screen.   More on layout   grid.

Modal navigation drawers can be used in any breakpoint, but are primarily used in compact and medium sizes where space is limited or prioritized for app content.

They can be swapped with standard drawers on expanded,   large  Window widths 1200dp to 1599dp, such as desktop.   More on large breakpoints  , and   extra-large  Window widths 1600dp and larger, such as ultra-wide monitors.   More on extra-large breakpoints   breakpoints.

*Illustration: Modal navigation drawer with 1 active destination and scrim.*

Modal navigation drawer using a scrim to block interaction with the rest of an app’s content

Modal navigation drawers are always opened by an action outside of the drawer, such as clicking a navigation   menu  Menus display a list of choices on a temporary surface.   More on menus   icon in a   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  .

Modal drawers can be dismissed by:

- Selecting a drawer item

- Tapping the scrim

- Swiping toward the drawer’s anchoring edge (for example, swiping right-to-left for a left-aligned navigation drawer)

*Illustration: Diagram noting a navigation menu icon in a navigation rail.*

A modal drawer opened by an action such as clicking a navigation menu icon (1)

Modal drawers can be dismissed by tapping the scrim or swiping the drawer toward its anchoring screen edge.

*Illustration: 2 modal navigations illustrating tapping the scrim or swiping to dismiss a modal drawer*

1. Dismiss by tapping the scrim
2. Dismiss by swiping the drawer

### Anatomy

Navigation drawers are essentially a   list  Lists are continuous, vertical indexes of text and images.   More on lists   contained within a   side sheet  Side sheets show secondary content anchored to the side of the screen.   More on side sheets  . They can also include headers, subheads, and   dividers  Dividers are thin lines that group content in lists or other containers.   More on dividers   to organize longer lists.

*Illustration: Navigation drawer diagram numbering 8 elements.*

Navigation drawers can include headers, subheads, and dividers to organize longer lists

- Active Indicator

- Icon

- Label

- Badge label

- Sheet

- Divider

- Section label (optional)

- Scrim

#### Sheet

A sheet holds all navigation drawer elements.   Side sheets  Side sheets show secondary content anchored to the side of the screen.   More on side sheets   are used as the container for standard and modal navigation drawers.

Navigation drawers that open from the side are always placed on the start edge of the screen, on the left for left-to-right (LTR) languages, and on the right for right-to-left (RTL) languages.

*Illustration: Modal navigation drawer opening from left side of screen.*

**Do**

A navigation drawer opens from the left side of the screen for left-to-right languages

#### Divider (optional)

Dividers  Dividers are thin lines that group content in lists or other containers.   More on dividers   can be used to separate groups of destinations within the navigation drawer.

*Illustration: Navigation drawer using horizontal dividers to separate a group of destinations*

**Do**

Use full-width dividers (1) to separate groups of destinations

*Illustration: Navigation drawer using horizontal dividers to separate individual destinations*

**Don’t**

Don’t use dividers to separate individual destinations

#### Active indicator

The active indicator is a background shape communicating which destination of the navigation drawer is currently being displayed.

*Illustration: Navigation drawer diagram numbering 1 element.*

The active indicator (1) is a background shape communicating which destination of the navigation drawer is currently being displayed

#### Label text and icons

Destinations in a navigation drawer take the form of actionable   list  Lists are continuous, vertical indexes of text and images.   More on lists   items. Each item describes its destination using label text and an optional icon.

*Illustration: Navigation drawer diagram numbering 2 elements.*

Actionable list items in a navigation drawer describe each destination using (1) an optional icon and (2) required label text

Label text should be clear and short enough that it isn’t cut off by the sheet.

*Illustration: Navigation drawer using only label text for 4 destinations. Label text “Inbox” in active destination.*

Navigation drawers can use text labels without icons

*Illustration: Navigation drawer with 1 truncated text label.*

**Do**

Keep text labels concise, but truncate them if they extend beyond the container width

*Illustration: Navigation drawer with 1 text label with wrapped label text.*

**Don’t**

Don’t wrap label text

*Illustration: Navigation drawer with 1 text label featuring smaller text.*

**Don’t**

Don’t shrink text size in order to fit a text label on a single line

Icons can supplement labels as indicators of a destination. When used, they should always be placed before text. Other app components and content should reference these icons.

*Illustration: Navigation drawer with active destination “Inbox” featuring recognizable icon.*

**Do**

Use recognizable icons when conventions exist

*Illustration: Navigation drawer with 4 destinations, 2 with text label and icon, 2 with only text label.*

**Don’t**

Don’t apply icons to some destinations and not others. Icons should be used for all destinations, or none.

#### Section label (optional)

Short subhead section labels can help group related destinations in the navigation drawer.

*Illustration: Navigation drawer showing subhead section labels.*

Related destinations can be grouped using short subhead section labels in the navigation drawer

#### Scrim (modal only)

Modal navigation drawers use a scrim to block interaction with the rest of the app. The scrim is placed directly behind the drawer’s sheet and can be tapped or clicked to dismiss the drawer.

*Illustration: Modal navigation drawer with scrim placed behind.*

Scrim applied behind a modal navigation drawer

### Responsive layout

A product’s navigation component should change to suit the   breakpoint  Breakpoints are opinionated window sizes where a layout changes to match available space, device conventions, and ergonomics (previously window size classes).   More on breakpoints   and form factor of the screen.

Modal navigation drawers can be used at any breakpoint but are most common in   compact  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints   and   medium breakpoints  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints  .

Standard navigation drawers are best for   expanded  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints  ,   large  Window widths 1200dp to 1599dp, such as desktop.   More on large breakpoints  , and   extra-large  Window widths 1600dp and larger, such as ultra-wide monitors.   More on extra-large breakpoints   breakpoints.

Use a transition when swapping components. For example, when switching from a portrait to landscape   layout  Layout is the visual arrangement of elements on the screen.   More on layout  , the   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails   should transform into a navigation drawer.

*Illustration: Navigation rail changing to navigation. drawer on a larger screen*

Standard navigation drawers change size to suit the device’s screen

#### Compact breakpoint

Use modal navigation drawers in   compact breakpoints  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  . Or swap the drawer for a navigation bar.

On web, when the screen size is smaller than 320   CSS pixels  CSS pixels are the most common unit of measurement when developing for the web.   More on CSS pixels  , swap the navigation drawer for a navigation bar to ensure   accessibility  Accessible design makes products usable for people with all kinds of abilities.   More on accessibility  .

*Illustration: Modal navigation drawer with 1 active destination.*

Use a modal navigation drawer on mobile screens

#### Medium & expanded breakpoints

Use a modal navigation drawer alone or with a navigation rail on   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   and   expanded  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints   breakpoints.

When a   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails   and modal navigation drawer are used together, the drawer can repeat destinations in the navigation rail as long as the drawer offers enough visual separation between levels of the navigation hierarchy.

A standard navigation drawer can be used in single pane layouts in expanded breakpoints.

*Illustration: Navigation drawer on tablet with 1 active destination.*

Use a navigation rail on tablet screens, or also allow a drawer to open and close via a menu icon

#### Large and extra-large breakpoints

For web experiences on laptop and desktop devices, use either a standard navigation drawer, or a   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails   that transitions into a modal navigation drawer.

*Illustration: Navigation drawer showing 1 active destination.*

Use a standard navigation drawer on large and desktop screens

### Behavior

#### Scrolling

Navigation drawers can be vertically scrolled, independent of the rest of the screen’s content and UI. If the   list  Lists are continuous, vertical indexes of text and images.   More on lists   of navigation destinations is longer than the height of the drawer, the drawer’s contents can be scrolled within the drawer.

*Illustration: A navigation drawer on the left region of an email app is scrolled vertically without disturbing the rest of the content.*

When a navigation drawer is scrolled, the body content should remain stationary

#### Visibility

Dismissible standard drawers can be used for   layouts  Layout is the visual arrangement of elements on the screen.   More on layout   that prioritize content (such as a photo gallery) or for apps where users are unlikely to switch destinations often. They should use a visible navigation   menu  Menus display a list of choices on a temporary surface.   More on menus   icon to open and close the drawer.

*Illustration: Side-by-side standard navigation drawer opened and then closed after tapping menu bar.*

A standard dismissible navigation drawer is opened and closed by tapping the navigation menu icon in the app bar (1), and remains open until the menu icon is tapped again (2)

Permanently visible standard drawers allow quick navigation between unrelated destinations. They can’t be closed or dismissed by the user.

*Illustration: Standard navigation drawer moving between destinations.*

A permanently-visible standard navigation drawer on desktop

#### Appearing

When a navigation drawer animates on screen, it uses an enter and exit transition pattern.

*Illustration: In an email app, navigation drawer opens on menu icon click, and closes on outside click.*

A navigation drawer animating on screen
