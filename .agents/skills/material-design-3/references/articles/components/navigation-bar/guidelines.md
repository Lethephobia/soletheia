# Navigation bar — Guidelines

[Official article](https://m3.material.io/components/navigation-bar/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: A nav bar with vertical items in a compact window, and horizontal items in a medium window.*

Navigation bars adapt to different breakpoints

### Usage

Navigation bars provide access to three to five destinations. The nav bar is positioned at the bottom of windows for convenient access.

Each destination is represented by an icon and label text. One navigation destination is always active.

When a navigation bar icon is tapped or focused, people are taken to the navigation destination associated with that icon.

*Illustration: A nav bar for a music app with 4 destinations: Home, Browse, Radio, Library, It’s in a compact window.*

Navigation bars can have three to five destinations

Navigation bars should be used for:

- Three to five main pages in the product

- Mobile or tablet only

Navigation bars shouldn’t be used for accessing single tasks, such as viewing one email.

*Illustration: A nav bar for a music app with 4 destinations: Home, Browse, Radio, Library. It’s in a medium window.*

On mobile or tablet, navigation bars should be used for top-level destinations

The navigation items can be vertical or horizontal.

- Use vertical items in compact windows Window widths smaller than 600dp, such as a phone in portrait orientation. More on compact breakpoints , like mobile

- Use horizontal items in medium windows Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation. More on medium breakpoints , like tablets

*Illustration: A nav bar with vertical items in a compact window, and horizontal items in a medium window.*

Vertical navigation items work best in compact windows. Horizontal items work best in medium windows.

For products with more than five navigation items, don’t use a navigation bar; the elements may collide and there likely won’t be enough space for translated text.

Instead, consider using   tabs  Tabs organize content across different screens and views.   More on tabs   to organize similar content within a page, or hide the navigation behind a menu icon using a   modal expanded navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  .

*Illustration: A nav bar with 7 items in a compact window.*

**Don’t**

Avoid putting more than five navigation items in a navigation bar

*Illustration: A nav bar with no labels for each page item.*

**Don’t**

Don’t remove the labels from navigation items

*Illustration: A nav bar with 2 page items.*

**Don’t**

Don’t use a navigation bar for fewer than three destinations. Instead, use tabs.

*Illustration: A nav bar is on the Library page of a music app. Tabs at the top of the page have secondary navigation for playlists, artists, albums, and songs.*

Use navigation for distinct pages and tabs for related content within a page

*Illustration: Nav bar using horizontal items in a compact window. The items are too wide and flow off screen.*

**Don’t**

Navigation bar destinations have fixed positions. Don’t scroll them or modify their positions.

### Anatomy

*Illustration: 6 elements of the nav bar.*

- Container

- Icon

- Label text

- Active indicator

- Large badge (optional)

- Small badge (optional)

#### Container

The container should always be placed at the bottom of the product and span the full length of the window. Navigation items are centered within the container.

The container has a color fill to provide separation from other content.

*Illustration: The nav bar at the bottom of a medium window has a color fill to differentiate from the background.*

The navigation bar container holds all elements

#### Navigation items

Navigation items hold all elements for each destination: the icon, label text, and active indicator. They can be vertical, with the text below the icon and indicator, or horizontal, with the icon and text beside each other inside the indicator.

Vertical items are best in   compact windows  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  , and horizontal items are best in   medium windows  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation   More on medium breakpoints  .

Horizontal items are centered in the nav bar with outer margins.

*Illustration: The nav bar in a medium window with padding on each side.*

The navigation bar is divided into equal-width segments with padding from the window edge

#### Icons

Navigation rail items must use icons that symbolize the content of their page. Browse popular icon.

Use a filled icon for the active destination and outlined icons for inactive destinations. If an icon doesn’t have a filled version, apply semibold weight to the icon instead.

*Illustration: An active nav item with a filled icon compared to inactive items with outlined icons.*

**Do**

Use filled icons when the navigation item is active

*Illustration: An active nav item with a semibold icon compared to inactive items with outlined icons.*

**Caution**

If a filled version of an icon is unavailable, the icon’s weight must increase

Active and inactive icons must have a minimum 3:1 contrast ratio with the container.

*Illustration: 4 nav items that are each different colors with low contrast with the background.*

**Don’t**

Don’t use multiple or low-contrast colors in a navigation bar, as they make it harder for people to distinguish the active item and navigate to other destinations

#### Active indicator

The active indicator shows which page from the nav bar is currently being displayed.

*Illustration: The current page in a nav bar has an active indicator.*

**Do**

Use the active indicator only for the active destination

*Illustration: All items in a nav bar have active indicators.*

**Don’t**

Don’t use the active indicator for more than one destination at a time

#### Label text

The label text should be a short, meaningful description of each navigation destination and another way for people to understand an icon’s meaning.

All navigation items require a label text. It should be 1-2 words.

*Illustration: A nav bar on a music app with clearly labelled destinations: home, browse, radio, library.*

Label text must be brief and clear

*Illustration: A nav bar with 1-word labels for each page.*

**Do**

Use brief text labels to identify the purpose of a destination

*Illustration: A nav bar with “Music catalog” for a label. The label is truncated.*

**Don’t**

Don’t wrap or truncate text as it can make the label hard to understand

*Illustration: A nav bar with “Music catalog” for a label. The label is a smaller size to make the text fit.*

**Don’t**

Don’t shrink longer text to fit on a single line

#### Badges (optional)

Navigation bars can display badges in the upper right corners of the destination icon.

Badges can contain dynamic information, such as the number of new messages.

*Illustration: A nav bar with a destination called “Go” with a small badge and one called “Saved” with a large badge saying “3.”*

Use a small badge to indicate an update, and a large badge to show the amount of updates

*Illustration: Horizontal nav items with the badges in the same place of the icon as vertical nav items.*

Badges overlap the icon in both vertical and horizontal navigation items

### Placement

The floating action button (FAB) is placed above the navigation bar. Nav bars are always placed at the bottom of the window.

*Illustration: The FAB should be right-aligned above the navigation bar*

**Do**

The FAB should be right-aligned above the navigation bar

*Illustration: A mobile page with a FAB overlapping a nav bar.*

**Don’t**

Don’t cover the navigation bar with a FAB

Navigation bars can be temporarily covered by dialogs, bottom sheets, navigation drawers, the on-screen keyboard, or other elements needed to complete a flow. They should not be permanently obstructed on any screen.

*Illustration: The navigation bar being covered by a bottom sheet when users take an action on screen.*

The search feature of the screen triggers the on-screen keyboard, temporarily covering the bottom navigation bar until the search flow is completed

### Adaptive design

Adaptive design allows an interface to respond or change based on context, such as the user, device, and usage. More on adaptive design

#### Resizing

Only use navigation bars for   compact  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints   and   medium  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints   breakpoints.

Compact: For narrow windows, use a navigation bar or modal navigation rail.

Medium: Use a navigation bar or navigation rail. Decide based on whether horizontal or vertical space is more important.

Expanded and extra-large: Use a navigation rail instead. Decide based on available window space and the number of navigation destinations.

*Illustration: A music app with a nav bar adapting to larger screens, where it changes to horizontal items, and then into a nav rail.*

Navigation bars are best suited for compact and medium breakpoints

The navigation bar container spans 100% of the window width.

*Illustration: Navigation bar spanning the full width of a compact window.*

Navigation bars use 100% of the screen width

The navigation bar is used on smaller devices. It’s not intended for desktop.

*Illustration: Navigation bar spanning the full width of an expanded window size.*

**Don’t**

Don’t use navigation bars for desktop layouts. Instead, use a navigation rail or tabs.

#### Presentation

In medium breakpoints, use horizontal nav items to better use available space.

Horizontal nav items should remain centered with the same padding at each breakpoint.

*Illustration: Horizontal nav items have the same width in medium and expanded windows. Only the padding changes.*

A navigation bar in horizontal orientation keeps the same spacing between destinations

### Behavior

#### Navigation

When selecting a navigation bar item not currently selected, the product navigates to that destination’s screen using a top level transition pattern. It can either remember where you left off, or reset to the default view.

- Preserve state: If someone has interacted with this destination, it returns to their scroll position, current tab, and in-line search status.

- Reset state: Any prior user interactions are reset, including scroll position, tab selection, and in-line search.

Choose the behavior that best suits the product and user needs. For example, an app that requires frequent switching between sections should preserve each section’s state.

*Illustration: After selecting an item on the bottom navigation bar, the app navigates to that destination’s screen*

After selecting an item on the bottom navigation bar, the app navigates to that destination’s screen

Re-selecting the currently active destination should reset the scroll position to the top of the page.

Don't swipe between destinations
Swiping across the screen does not navigate between destinations, and is not supported by the navigation bar. Swipe behavior should be reserved for related items, such as cards in a carousel, or actions such as archiving a list item.

*Illustration: Selecting the currently active nav item scrolls the page content back to the top.*

Selecting the already selected navigation item scrolls to the top of the screen

#### Scrolling

Upon scroll, the navigation bar can appear or disappear.

Don’t hide the navigation bar on scroll when a screen reader is active.

*Illustration: When scrolling on the page, the nav bar scrolls the opposite direction off screen.*

Scrolling downward can hide the navigation bar; scrolling upward reveals it

#### Selection

The icon becomes filled and the active indicator expands from the center of the icon when switching between destinations.

The active indicator animation should only apply on one axis to better represent a flat, shared plane.

*Illustration: The active indicator expands from the target when a destination is selected*

An active indicator appears when the item is selected.

When a destination is tapped, the destination screens use a top level transition pattern. In addition, the icon becomes filled and the active indicator expands from the center of the icon.

*Illustration: Selecting the home item changes the entire page contents.*

Tapping a destination uses a top level transition pattern
