# Navigation rail — Guidelines

[Official article](https://m3.material.io/components/navigation-rail/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Colorful, purple navigation rail shown collapsed and expanded.*

Use the menu icon to transition between collapsed and expanded navigation rails

### Usage

The navigation rail can display navigation items, a menu, and a   floating action button  Floating action buttons (FABs) help people take primary actions.   More on FABs   (FAB) in a vertical orientation.

There are two variants of navigation rails, collapsed and expanded, which can easily transform into each other when the menu button is selected.

#### Collapsed

The collapsed nav rail runs along the leading edge of the window, and should contain 3–7 navigation items. It should not be hidden.

It can be used in   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   to   extra large breakpoints  Window widths 1600dp and larger, such as ultra-wide monitors.   More on extra-large breakpoints  , such as tablets and desktop. In medium windows with few destinations, consider using a   navigation bar  Navigation bars let people switch between UI views on smaller devices.   More on navigation bars   instead.   Compact windows  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints   should always use a navigation bar.

*Illustration: Collapsed navigation rail with “timer” icon on FAB.*

A navigation rail should be the only visible navigation element

#### Expanded

The expanded navigation rail can be standard or modal, and should always open from a menu icon. An expanded rail can reveal secondary destinations not visible when collapsed.

The standard configuration is placed beside body content. It’s best for larger windows with lots of available space.

The modal configuration overlaps the body content, and should be opened from a menu icon. Use the modal configuration for:

- Information dense layouts where space is limited

- Products with many navigation items

*Illustration: Expanded navigation rail shown expanded by default and expanded over screen content.*

A navigation rail can be expanded by default on larger screen sizes, or can be expanded over content on smaller screen sizes

In immersive experiences, the expanded navigation rail can be hidden entirely, appearing only when the menu icon is selected.

The collapsed navigation rail should not be hidden.

*Illustration: Navigation rail and hidden navigation rail with menu icon button for expansion.*

The expanded navigation rail can also be hidden, appearing only when the menu icon is selected

### Anatomy

*Illustration: 10 elements of expanded and collapsed navigation rails.*

- Container

- Menu (optional)

- Floating action button (FAB) (optional)

- Icon - active

- Label text - active

- Active indicator

- Icon - inactive

- Large badge (optional)

- Large badge label

- Small badge

- Label text - inactive

#### Container

The navigation rail should be placed on the leading edge of the window. This is the left side for left-to-right languages, and the right side for right-to-left languages.

The container fill can be turned off so the nav rail appears directly on the surface. When doing this, make sure all items have a minimum of 3:1 color contrast.

*Illustration: Right-to-left navigation rail in Hebrew, and left-to-right navigation rail in English.*

The navigation rail should be placed on the leading edge of the window

The navigation rail should always run vertically along the side of a layout. Don’t make it horizontal.

Use a   navigation bar  Navigation bars let people switch between UI views on smaller devices.   More on navigation bars   for horizontal navigation.

*Illustration: Horizontal navigation rail on timer screen.*

**Don’t**

Don’t use the navigation rail horizontally. Use a navigation bar instead.

Navigation rail items can be aligned as a group to the top or center of a layout. On tablets, use center alignment to make it easier to reach items.

The menu icon and FAB should always be top-aligned.

*Illustration: Navigation rails with different alignments.*

Top and center aligned rail destination placement

#### Menu (optional)

The menu button can transition between the collapsed and expanded navigation rails.

Once expanded, the rail can reveal secondary destinations.

When the navigation rail is expanded, the menu icon should change to represent that it can be collapsed.

*Illustration: Expanded and collapsed navigation rails controlled by a menu icon button.*

A navigation rail can expand to reveal more destinations

#### Floating action button (FAB) (optional)

The container of the navigation rail is ideal for anchoring the FAB to the top of a screen, placing the app’s key action above navigation destinations.

When nested within another component, such as the navigation rail, the FAB's resting elevation should be level 0.

*Illustration: Navigation rail with a FAB button at the top of the screen.*

**Do**

A top-aligned FAB in the navigation rail

*Illustration: Navigation rail with a FAB button at the bottom of the screen.*

**Don’t**

Avoid placing the FAB below navigation items

The top of the rail can also be used for a logo, however avoid using logos that could be mistaken as buttons.

Don’t use a logo as a menu button to expand the navigation rail.

*Illustration: Navigation rail with Material design logo at the top of the screen.*

**Caution**

Use caution when placing logos in the rail where they might be confused with an action or destination

#### Active indicator

The active indicator shows which page is being displayed.

*Illustration: Navigation rail with active indicators present for the current screen.*

**Do**

Use the active indicator only for the current open page

*Illustration: Navigation rail with active indicators present for all navigation items.*

**Don’t**

Don’t use the active indicator for more than one navigation item at a time

The active indicator hugs the label text in the expanded nav rail. To achieve a similar style to the baseline   navigation drawer  Navigation drawers let people switch between UI views on larger devices. In the expressive update, use an expanded navigation rail.   More on navigation drawers  , consider modifying the active indicator to fill the container.

The target area should always span the full width.

*Illustration: Navigation rail with active indicator that hugs the text and icon.*

The active indicator hugs contents in the expanded nav rail

*Illustration: Navigation rail with active indicator that is larger than the content within it.*

Override the indicator to fill the container to more closely resemble the baseline navigation drawer

#### Icons

Navigation rail items must use icons that symbolize the content of their page. Browse popular icons on Google Fonts.

*Illustration: Navigation rail with icons that fit the destinations, like a timer icon and label leading to a timer feature.*

Icons should symbolize the content of the page they open

When a destination is selected, the icon fills and changes color. An active indicator appears behind the icon.

*Illustration: Icons with and without an active indicator.*

Selected navigation items have an active indicator, a filled icon, and a more prominent color

#### Label text

The label text should be a short, meaningful description of each navigation destination and another way for users to understand an icon’s meaning.

All navigation items require a one word label text.

*Illustration: Navigation rail with clear text labels.*

**Do**

Write clear and concise labels that describe the destination page

Avoid wrapping long labels when possible. If necessary, create a line break between words, or hyphenate longer words.

*Illustration: Navigation rail with lengthy text labels.*

**Caution**

Break up longer phrases into two text lines if necessary

Labels should be short enough to not be truncated. Don’t shrink the type scale to fit longer text labels.

*Illustration: Navigation rail with truncated text label with ellipses.*

**Don’t**

Don’t truncate or display an ellipsis in place of label text

*Illustration: Navigation rail with small text label.*

**Don’t**

Don’t reduce the type size to fit more characters into a destination label

#### Badges

Navigation rail icons can include badges to communicate dynamic information about the destination, such as counts or status.

In compact nav rails, the badge is placed in the upper right corner of the icon. In expanded nav rails, the badge should be placed next to the label text.

*Illustration: Navigation rail with badges on each icon.*

1. Small badge on a rail destination
2. Large badge with a number
3. Large badge with a maximum character count

#### Divider (optional)

A vertical divider can help separate the rail from app content. The divider should be positioned on the edge of the rail container that’s adjacent to the app’s content area.

*Illustration: Navigation rail with divider separating it from screen content.*

A divider can make the navigation rail container distinct from other on-screen content

### Placement

In adaptive layouts, the navigation rail should be placed outside any   panes  Panes are layout containers that house other components and elements within a single app. A pane can be: fixed, flexible, floating, or semi permanent.   More on panes  , always along the leading edge of the window. Don’t place it within body content.

When the navigation rail is hidden, the body content can fill in the remaining space as long as the menu icon is still accessible.

Tabs  Tabs organize content across different screens and views.   More on tabs   can be used alongside a navigation rail to create an extra layer of visible navigation.

*Illustration: Navigation rail collapsed next to screen content, and expanded overlaying screen content with secondary destinations.*

Expanded navigation rails can open from menu buttons on mobile

### Adaptive design

For more, see adaptive design.

#### Resizing

When moving from a large screen to a small screen, a navigation rail can transform into a navigation bar, providing the same quick access in a configuration that’s easier to use on smaller displays. Never use the navigation rail and navigation bar simultaneously.

Only use navigation rails for medium breakpoints and larger. Don’t use a navigation bar. If there are more than five destinations, consider using a modal expanded nav rail instead.

Compact: Don’t use a standard navigation rail for compact layouts due to space constraints. Use a navigation bar instead.

Medium: Use a navigation rail, especially if prioritizing persistent vertical navigation over maximizing vertical content space.

Expanded to extra-large: Use a navigation rail, not a navigation bar. Consider available horizontal space and the number of destinations when choosing between standard and modal.

*Illustration: Navigation bar on a phone screen and navigation rail on a tablet screen.*

On smaller devices, use a navigation bar. On larger displays, use a navigation rail.

#### Presentation

When the navigation rail transitions from collapsed to expanded, the contents of the page should automatically adjust to fit.

The contents of the navigation rail also expand to fill the space. For example, the FAB should transition into an extended FAB.

Extra destinations can be shown in an expanded nav rail.

*Illustration: Extra destinations in an expanded navigation rail.*

Use a standard expanded rail when there are secondary destinations or actions that have lower priority than the main navigation items

### Behavior

#### Scrolling

Destinations in the navigation rail should remain visible and fixed when scrolling vertically.

*Illustration: Screen content scrolls while rails stay fixed.*

Rail destinations remain fixed while on-screen content scrolls vertically

If a layout scrolls horizontally, the rail can scroll off-screen or remain fixed. To distinguish that content is scrolling underneath the rail, use a divider or add elevation to the rail.

*Illustration: A nav rail with a divider between it and the page’s content.*

A divider and color fill change create visual distinction between the rail and horizontally scrolling content

*Illustration: A nav rail with slight elevation.*

Elevating the rail to level 1 creates visual distinction between the rail and horizontally scrolling content

#### Selection

When a destination is tapped, the destination screen uses a top level transition pattern. In addition, the icon becomes filled and the active indicator expands from the center of the icon.

*Illustration: Selection transition between one navigation item and another.*

Tapping a destination uses a top level transition pattern

#### Back

On Android, a gesture called predictive back allows people to swipe left or right on the screen to go back or dismiss modal components.

- Previous screen is revealed in a preview to signal the destination

- Predictive back only applies to the modal expanded navigation rail.

A list of compatible components is available on the gestures page.

*Illustration: Modal expanded navigation rail with Android predictive back feature.*

The nav rail pops off the edge of the window during the predictive back gesture
