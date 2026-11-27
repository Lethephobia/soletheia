# FAB menu — Guidelines

[Official article](https://m3.material.io/components/fab-menu/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: On a page of music albums, a FAB menu shows options to make a new playlist, collection, or station.*

Use the FAB menu to show multiple related actions in a prominent, expressive style

### Usage

A FAB menu opens from a FAB to show multiple related actions. It should always appear in the same place as the FAB that opened it.

This makes actions immediately accessible, and keeps the UI clean by concealing actions when they’re not needed.

Don’t open a FAB menu from an   extended FAB  Extended floating action buttons (extended FABs) help people take primary actions.   More on extended FABs   or any other component.

*Illustration: 1 mobile screen with a FAB, 1 with a FAB menu. Both are right aligned.*

The FAB menu should always open from a FAB

The FAB menu should be aligned to the trailing edge of the window.

In right-to-left (RTL) languages, this means the FAB and FAB menu should be aligned to the left edge, and the layout of elements should be mirrored.

*Illustration: 1 mobile screen with a FAB, 1 with a FAB menu. Both are left aligned and mirrored for a right-to-left language.*

In RTL languages, the FAB menu should be left-aligned with the icon and text placement mirrored

FAB menus can contain 2–6 items. These should be closely related under a single action, like Share.

Avoid grouping unrelated actions in the same FAB menu.

*Illustration: A FAB menu with 5 options on a photo gallery UI.*

**Do**

FAB menus can have 2-6 items

*Illustration: A FAB menu with 1 option on a photo gallery UI.*

**Don’t**

Don’t use a FAB menu with one item

When a FAB is paired with other components, like the   floating toolbar  Floating toolbars float on top of page content and can provide contextual, dynamic actions.   More on toolbars   or   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  , don’t use the FAB menu. This prevents cognitive overload and interface clutter.

*Illustration: A toolbar with a FAB directly next to it.*

**Do**

FABs can be placed next to toolbars and other components

*Illustration: A toolbar with a FAB menu next to it.*

**Don’t**

Don't use a FAB menu with a toolbar or navigation rail

#### Color sets

FAB menus have three color sets: primary, secondary, and tertiary. Use the color set that best matches the FAB color style.

Use the primary FAB menu color set with the primary or primary container FAB color styles.

*Illustration: A FAB menu using the primary color set.*

A primary FAB is paired with a primary FAB menu

Use the secondary FAB menu color set with the secondary or secondary container FAB color styles.

*Illustration: A FAB menu using the secondary color set.*

A secondary FAB is paired with a secondary FAB menu

Use the tertiary FAB menu color set with the tertiary or tertiary container FAB color styles.

*Illustration: A FAB menu using the tertiary color set.*

A tertiary FAB is paired with a tertiary FAB menu

### Anatomy

*Illustration: 2 elements of a FAB menu.*

- Close button

- List item

FAB menu items should always have label text. The icons shouldn’t be removed since they make each item easy to identify.

*Illustration: A FAB menu with 3 options for selecting Food, People, or Nature. There are no icons next to the text.*

**Caution**

Only remove the icon if necessary. The icon provides a differentiation between items.

*Illustration: A FAB menu with 3 options for selecting Food, People, or Nature. The options are only icons, no text.*

**Don’t**

Don’t remove the label

The list item should always hug its contents and look consistent. Avoid truncating text or setting fixed widths. All FAB menu elements should be rounded.

*Illustration: A FAB menu used out of the box with no configurations.*

**Do**

Keep the padding between the container and icon, icon and text, and text and container consistent

*Illustration: FAB menu items are equal width despite having different lengths of text.*

**Don’t**

Don’t expand container sizes

*Illustration: FAB menu items are square instead of round.*

**Don’t**

Don’t change FAB menu shapes

### Adaptive layout

The FAB menu can open from any sized   FAB  Floating action buttons (FABs) help people take primary actions.   More on FABs  . Use with a FAB size suitable for the window size class. For example, larger FABs are recommended for larger windows.

*Illustration: The same FAB menu used in medium and compact window sizes.*

The FAB menu works in any window size. Pair it with the FAB suitable for that window size.

The FAB menu should remain anchored to the same corner or edge regardless of window size.

In large and extra large windows, the FAB and FAB menu margins should increase from 16dp to 24dp.

*Illustration: A FAB menu with 24dp margins from the edge of the window.*

On desktop, use larger FABs and margins

On web, the FAB menu uses a   menu  Menus display a list of choices on a temporary surface.   More on menus   component for an experience that's consistent with other desktop apps.

*Illustration: A FAB menu using menu component on web and traditional FAB menu on compact screen.*

The same FAB menu options on both large window (left) and an Android compact window (right)

### Behavior

#### Appearing

The FAB should transform into the close button of the FAB menu. The menu items should appear using the enter and exit transition.

Originate the transition from one of the FAB's trailing corners, preferably the top-aligned corner.

*Illustration: A FAB transforms into a FAB menu while anchoring the animation to the top right corner of the FAB.*

Animate FAB menus from the top-aligned corner of FABs

To ensure accessibility for keyboard users on the web, avoid positioning the FAB menu to completely obscure the focus indicator of an actionable element.

Partially covering the desired element is fine, as long as the focus indicator is visible.

*Illustration: FAB menu doesn’t obscure actionable element and its focus indicator.*

**Do**

Ensure the actionable element and its focus indicator are visible behind the FAB menu

*Illustration: FAB menu obscures both an actionable element and its focus indicator.*

**Don’t**

Don’t block an actionable element and its focus indicator completely with the FAB menu

#### Scrolling

When window height is limited, like when viewing phones in horizontal orientation, FAB menu items can scroll.

The items should scroll behind the close button.

*Illustration: A FAB menu with 6 items scrolls off screen on a horizontal-oriented device. Scrolled items move behind the close button.*

FAB menus can scroll if the window height is too short to contain all the options

#### Expanding

Any FAB menu item can expand and adapt to any shape using a container transform transition pattern. This includes a surface that is part of the app structure, or a surface that spans the entire screen.

*Illustration: A FAB menu item expands and transforms into a full screen dialog.*

FAB menu items can transition into any kind of shape when selected
