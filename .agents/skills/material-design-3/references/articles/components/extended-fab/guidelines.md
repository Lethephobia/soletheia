# Extended FABs — Guidelines

[Official article](https://m3.material.io/components/extended-fab/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: Vibrant extended FAB on an email screen.*

Extended FABs are more prominent than regular FABs

### Usage

Use an extended FAB on screens with long, scrolling views that require persistent access to an action, such as a checkout screen.

Use it when label text helps understand the main action, or to add further emphasis to the button.

*Illustration: A centered extended FAB is used to check out in a shopping app.*

Extended FABs ensure the main action is visible at all times

*Illustration: Extended FAB on an article with lots of body content to publish that article.*

Use an extended FAB to provide constant access to a primary action above long-scrolling surface content

*Illustration: Extended FAB on a task list to create a new task.*

Use an extended FAB to emphasize a page’s primary action

#### Additional emphasis

The extended FAB can provide more emphasis and clarity to a product’s primary action.

Since it has room for both a text label and icon, the extended FAB can be effective where an icon alone is ambiguous. However, the relationship between an extended FAB's icon and label should be clear.

*Illustration: Extended FAB labeled “find flights” with an airplane icon, which would be unclear on its own.*

An extended FAB can be effective where an icon alone is too vague

Like the regular FAB, only one extended FAB should be used per screen.

Multiple FABs compete for attention.

If additional high-level actions are required, consider adding more buttons elsewhere on the page.

*Illustration: An extended FAB used on a screen.*

**Do**

Only show one prominent action at a time with the extended FAB

*Illustration: 2 extended FABs used on 1 screen.*

**Don’t**

Don’t use multiple extended FABs in one screen as it disrupts visual hierarchy

The extended FAB shouldn't be used as an option in a set of actions.

Instead, use filled buttons for a similar level of emphasis.

*Illustration: Filled button labeled “finish setup” next to a “back” button.*

**Do**

Use a button with appropriate styling to emphasize it in a group of buttons

*Illustration: Extended FAB labeled “finish setup” next to a “back” button.*

**Don’t**

Don’t use the extended FAB to convey an option in a set of actions

#### Choosing a size

There are three variants of extended FABs: small, medium, and large.

Choose an appropriately-sized extended FAB to add the right amount of emphasis for an action.

In compact windows with one prominent action, the large extended FAB can be appropriate.

In larger breakpoints, use a medium or large extended FAB.

*Illustration: 1 large, 1 medium, and 1 small extended FAB on 3 different screen sizes.*

There are three sizes of extended FABs

### Anatomy

*Illustration: 3 extended FAB elements.*

- Container

- Label text

- Icon (optional)

#### Container

The extended FAB container is a rounded rectangle that hugs its contents.

The extended FAB grows and shrinks with text length.

*Illustration: Fixed-width extended FAB, centered, ignoring layout grid.*

The extended FAB container hugs the icon and text

#### Icon (optional)

An extended FAB's icon should intuitively represent its action.

*Illustration: Extended FAB without an icon, labeled “Save draft”.*

**Do**

Unlike standard FABs, extended FABs don't require an icon

*Illustration: Extended FAB with icon only, with no label text.*

**Don’t**

An extended FAB can't have an icon without a text label

#### Label text

The extended FAB’s label should clearly describe its action.

Use 1–2 words at most. Keep in mind that localization may increase the amount of characters and width of the extended FAB.

*Illustration: Extended FAB with short text “Save”.*

**Do**

Shorten the text as much as needed. Include an icon for additional context.

*Illustration: Extended FAB with wrapping text “Save draft in folder”.*

**Don’t**

Avoid wrapping or truncating text

### Placement

*Illustration: Extended FAB placed above navigation bar.*

**Do**

Place the extended FAB above the rest of the UI, off of elements like app bars

*Illustration: Extended FAB overlaid on a docked toolbar.*

**Don’t**

Don’t place the extended FAB on top of toolbars. It disrupts the consistency of the elevation and surface layers.

*Illustration: Extended FAB below an app bar at the top of a mobile screen.*

**Don’t**

Don’t place the extended FAB in the upper half of a mobile screen, as it disrupts the reading of the UI

*Illustration: An extended FAB labeled "Confirm" on a dialog to "Confirm your location".*

**Don’t**

Don’t place extended FABs on cards or inside other containers

Avoid putting other floating components, like the   floating toolbar  Floating toolbars float on top of page content and can provide contextual, dynamic actions.   More on toolbars  , on screen with the extended FAB.

*Illustration: The extended FAB is next to a floating toolbar.*

**Don’t**

Floating toolbars can be paired with FABs, but not extended FABs

### Responsive layout

The FAB and extended FAB can transform into each other depending on available space and layout.

In a   collapsed navigation rail  Collpased navigation rails take up minimal space and are best for medium windows and wider.   More on navigation rails  , a FAB would be used. When the rail is expanded, the FAB can transform into an extended FAB.

*Illustration: Example of extended FAB transforming into standard FAB.*

When space is limited, an extended FAB can transform into a FAB

#### Right-to-left languages

Extended FABs should mirror their elements in right-to-left (RTL) languages.

*Illustration: Extended FAB in a left-to-right language placed at the bottom right of a screen. The icon is to the left of the text.*

Icons should be placed to the left of labels for left-to-right (LTR) languages

*Illustration: Extended FAB in a right-to-left language placed at the bottom left of a screen. The icon is to the right of the text.*

Icons should be placed to the right of labels for RTL languages

#### Breakpoints

In   compact  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints   and   medium breakpoints  Window widths from 600dp to 839dp, such as a tablet or foldable in portrait orientation.   More on medium breakpoints  , the extended FAB should be placed at the bottom of the screen, either center-aligned or aligned to the trailing edge of the window.

*Illustration: Extended FAB center-aligned on a mobile screen.*

The extended FAB can be center-aligned

*Illustration: Extended FAB right-aligned on a mobile screen.*

The extended FAB can be aligned to the trailing edge of the window

In   expanded  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints   and larger breakpoints, the extended FAB should appear either:

- At the bottom right edge of the window, in both LTR and RTL languages

- Within the navigation rail

*Illustration: Extended FAB at bottom right of screen.*

The extended FAB can be right-aligned in both LTR and RTL languages

*Illustration: Extended FAB in navigation drawer.*

The extended FAB can be at the top of the expanded navigation rail

### Behavior

#### Appearing

The extended FAB surface expands when appearing on screen using an enter and exit transition pattern.

*Illustration: Extended FAB appearing on screen.*

An extended FAB expands when appearing on screen

#### Expanding

The extended FAB can expand and adapt to any shape using a container transform transition pattern.

This includes a surface that is part of the app structure, or a surface that spans the entire screen.

*Illustration: Extended FAB adapting to various shapes.*

An extended FAB can expand and adapt to any shape

#### Transforming

The extended FAB can transform into a FAB on scroll to temporarily take up less space on screen.

*Illustration: Extended FAB transforming into a FAB when the page is scrolled.*

An extended FAB can transform into a FAB

#### Scrolling

The extended FAB can transform into a FAB when scrolling down, and back to an extended FAB when scrolling up.

*Illustration: Extended FAB transforming while scrolling.*

An extended FAB collapses and expands when scrolling

When the FAB switches to an extended FAB, the following transitions occur:

- The FAB shape changes

- FAB icon moves to the left

- FAB text label fades in

*Illustration: FAB transforming into extended FAB.*

FAB switches to an extended FAB
