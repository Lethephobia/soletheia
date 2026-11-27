# FABs — Guidelines

[Official article](https://m3.material.io/components/floating-action-button/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: 3 screens with various FAB sizes.*

FABs have multiple sizes that scale with the breakpoint

### Usage

Use a FAB for the most important action on a screen; it appears in front of all other content.

The FAB can be aligned left, center, or right. It can be positioned above the navigation bar, or nested within it.

*Illustration: A Compose FAB is positioned above a nav bar on a mobile email inbox.*

FABs can use dynamic color

There are three FAB sizes:

- FAB

- Medium FAB (most recommended)

- Large FAB

Choose the FAB size based on the visual hierarchy of your layout.

Note: The small FAB is no longer recommended.

*Illustration: 3 FAB sizes.*

- FAB

- Medium FAB

- Large FAB

The FAB is the smallest size, and is best used in   compact windows  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints   where other actions may be present on screen.

The medium FAB is recommended for most situations, and works best in compact and   medium windows  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints  . Use it for important actions without taking up too much space.

A large FAB is useful in any window size when the layout calls for a clear and prominent primary action, but is best suited for   expanded  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints   and larger breakpoints, where its size helps draw attention.

*Illustration: A medium FAB over an email app UI.*

Use a medium FAB in most breakpoints

*Illustration: A large FAB over an email app UI.*

Use a large FAB when the primary action needs to be prominent

*Illustration: A photo feed with no FAB.*

**Do**

FABs are not needed on every screen, such as when images represent primary actions

*Illustration: A screen with 3 FABs makes it hard to tell what the primary action should be.*

**Don’t**

Don't display multiple FABs on a single screen

A FAB can transform into an   extended FAB  Extended floating action buttons (extended FABs) help people take primary actions.   More on extended FABs   on larger screens, or it can transition into a FAB menu when selected. Use a FAB menu when there are many kinds of actions relevant to the FAB.

More on FAB menus

*Illustration: A extended FAB saying “Share” with a less popular share icon.*

Use the extended FAB when label text is necessary

*Illustration: A FAB menu showing 3 actions related to sharing.*

Use the FAB menu when there are many kinds of actions relevant to the FAB

### Actions

A FAB can trigger an action on the current screen, or it can perform an action that creates a new screen.

A FAB promotes an important, constructive action such as:

- Create

- Favorite

- Share

- Start a process

*Illustration: FABS for 12 common actions including, create, edit, and navigate.*

**Do**

Use FABs for primary, positive actions

Avoid using a FAB for minor or destructive actions, such as:

- Archive or trash

- Alerts or errors

- Limited tasks like cutting text

- Controls better suited to a toolbar, like to adjust volume or font color

*Illustration: FABs for 18 minor or destructive actions, such as cut, trash, and volume.*

**Don’t**

Don’t use FABs for minor, overflow, unclear, or destructive actions

### Anatomy

*Illustration: 2 elements of a FAB.*

- Container

- Icon

#### Container

The FAB is typically displayed in a square container. The container shouldn’t be covered by other elements, such as badges.

The container must have sufficient color contrast with the surface it’s placed on.

*Illustration: A bright colored FAB has high contrast with the background.*

A FAB container color needs to stand out from its background

#### Icon

An icon in a FAB should be clear and understandable. When hovering over a FAB on web products, FABs should display a tooltip with an accompanying icon text label. Use a filled icon instead of an outlined icon.

A FAB shouldn't contain notifications or actions found elsewhere on a screen.

*Illustration: 4 FABs each with a simple icon.*

**Do**

Use clear and simple icons such as add, message, or edit

*Illustration: 4 FABs each with an ambiguous icon.*

**Don’t**

Don’t use confusing or open-ended icons to symbolize less common actions

### Adaptive design

In   compact  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints   and   medium breakpoints  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints  , the best place for the FAB is typically the lower right corner of a screen, since it’s easy to reach and is less likely to cover important content.

In   expanded breakpoints  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints  , consider placing the FAB in the upper left corner, like in the   navigation rail  Navigation rails let people switch between UI views on mid-sized devices.   More on navigation rails  . This positions it as one of the first interactive elements people see when they land on the page.

Adjust the size of the FAB based on the context. Use a medium FAB for mobile layouts, and large FAB for tablets and large screens.

*Illustration: Large screen layout showing FAB in upper left region of the screen, below navigation rail icon.*

For large screens, place the FAB in the upper left corner

*Illustration: A screen layout with several interactive elements. A single FAB is in the navigation rail.*

**Do**

A FAB can be used within a navigation component, such as a navigation rail

*Illustration: A busy screen layout with 8 cards, each with their own FAB.*

**Don’t**

Individual components, such as cards, shouldn’t have their own FAB

### Behaviors

#### Appearing

When a FAB animates on screen, it expands outward from a central point. The icon within it can be animated as well.

While FABs should be relevant to screen content, they aren't attached to the surface on which content appears. FABs move separately from other UI elements because of their relative importance.

Screen transitions
FABs can morph to launch related actions. When a screen changes its layout, the FAB should disappear and reappear during the transition.

Reappearance
The FAB should only reappear if it's relevant to the new screen. It should reappear in the same position, if possible.

*Illustration: FAB appearing from the bottom of the screen, moving to a position above the navigation bar.*

FAB animating on screen

#### Expanding

The FAB can expand and adapt to any shape using a container transform transition pattern. This includes a surface that's part of the app structure, or a surface that spans the entire screen.

The FAB can also transition into a FAB menu.

More on FAB menus

*Illustration: Compose FAB expands to container size, opening a draft email screen.*

FABs can expand and adapt to any shape

#### Scrolling

FABs remain in place on scroll.

Extended FABs can collapse into a FAB on scroll and expand on reaching the bottom of the view.

*Illustration: Extended FAB collapsed into a FAB when scrolling on the page.*

FABs stay in place above a scrolling background

#### Moving across tabs

When tabs are present, the FAB should briefly disappear, then reappear when the new content moves into place. This shows that the FAB is not connected to any particular tab.

*Illustration: FAB blinks away and reappears with new screen content.*

**Do**

The FAB should disappear and reappear when switching pages

Don't animate the FAB with body content.

*Illustration: FAB moves horizontally when scrolling between tabs.*

**Don’t**

Don’t keep the FAB on screen when switching pages
