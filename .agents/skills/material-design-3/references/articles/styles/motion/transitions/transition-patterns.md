# Transitions — Transition patterns

[Official article](https://m3.material.io/styles/motion/transitions/transition-patterns) · [Topic index](../../../../styles.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

M3 transitions use the legacy easing and duration system. They'll eventually be updated to use the motion physics system.

Transitions are short animations that connect individual elements or full-screen views of an app. They are fundamental to a great user experience because they help users understand how an app works. Well-designed transitions makes an experience feel high quality and expressive. They should be the top priority for a strong motion implementation.

These are six common transition patterns:

- Container transform

- Forward and backward

- Lateral

- Top level

- Enter and exit

- Skeleton loaders

*Illustration: Small, colorful blobs are animated with different motion styles corresponding to the six transition patterns.*

### Container transform

This pattern is used to seamlessly transform an element to show more detail, like a Card expanding into a details page.

- Commonly used with: Cards, lists, image galleries, search boxes, sheets, FABs, and chips

- Read more: UX Research, Guidelines, Android implementation

Persistent elements are used to seamlessly connect the start and end state of the transition. The most common persistent element is a container, which is a shape used to represent an enclosed area. It can also be an important element, like a hero image. Of all transition patterns, this one creates the strongest relationship between elements. It's also perceived to be the most expressive.

*Illustration: Podcast app is selected from home screen, then individual card is selected, both taking over the screen.*

A container transform is used when opening an app and a card. This makes the relationship between screens clear and gives an expressive quality to the transition.

##### Between full-screen views

*Illustration: 1-year memory of flowers is selected within a carousel and takes over screen.*

A container transform is used to expand this image to a fullscreen view

*Illustration: Individual message is selected in messaging app and expands to view complete message.*

A container transform is used to expand this List item to a fullscreen view

*Illustration: Grocery list is selected within notes and expands to take over screen.*

A container transform is used to expand this Card and Search box to a fullscreen view

##### Within a screen

*Illustration: Search box for replies within messaging app expands to reveal recent searches and contacts.*

A container transform is used to expand this search box

*Illustration: FAB is selected and expands to reveal Compose Now action and shortlist of contacts.*

This container transform FAB transition has a persistent container and icon

*Illustration: Song is selected from banner on bottom of screen and expands to take over.*

A container transform is used on an expanding Sheet

### Forward and backward

This pattern is used for navigating between screens at consecutive levels of hierarchy, like navigating from an inbox to a message thread.

- Commonly used with: Lists, cards, buttons, links

- Read more: Guidelines, Android implementation

A horizontal sliding motion indicates moving forward or backward between screens. Android and iOS have different default styles:

1. Android uses a fade as screens slide. This reduces the amount of motion, since the screens don't have to slide the full width of the device.

2. iOS uses a parallax effect, meaning the background slides slower than the foreground. This also reduces the amount of motion.

*Illustration: Two motions contrasted in messaging app, with top showing Android’s fading movement and bottom showing iOS’s swiftly moving foreground transition.*

- Android’s default forward and backward transition

- iOS’ default forward and backward transition

*Illustration: WiFi set-up screen demonstrates Android fade effect when next button is selected.*

A filled button on Android uses a forward and backward transition

*Illustration: Music card uses iOS transition to move back to music app.*

A card on iOS uses a forward and backward transition

*Illustration: Fading transitions between photos app search bar and selection of Family &amp; friends option.*

A search icon button in Android uses a forward and backward transition

*Illustration: Email is selected from inbox demonstrating Android transition.*

Tapping a list item on a tablet uses a forward and backward transition

### Lateral

This pattern is used for navigating between peer content at the same level of hierarchy, like swiping between tabs of a content library.

- Commonly used with: Tabs, carousels, and image galleries

- Read more: Guidelines

Lateral transitions use a sliding motion similar to a forward and backward pattern, but it does not use a fade or parallax effect. Instead elements are grouped and slide in unison, creating a strong peer relationship. This also hints at being able to gesturally swipe elements to navigate.

*Illustration: Toggling between tabs for artists and albums in music app reveals lateral movement.*

A lateral transition is used when tapping or swiping a Tab component

*Illustration: Photos are swiped through horizontally, each filling the screen.*

A lateral transition is used when swiping through a photo album

*Illustration: Carousel is scrolled through horizontally without use of fades.*

A lateral transition used with a Carousel component

### Top level

This pattern is used to navigate between top-level destinations of an app, like tapping a destination in a Navigation bar.

- Commonly used with: Navigation bar, navigation rail, and navigation drawer

- Read more: Guidelines, Android implementation

The exiting screen quickly fades out and then the entering screen fades in. Since the content of top level destinations isn't necessarily related, the motion intentionally does not use grouping or persistent elements to create a strong relationship between screens.

*Illustration: Home and Music options in the navigation are toggled between with fading indicating distinctness of items.*

A navigation bar uses a top level transition

*Illustration: Inbox menu item selected fades to reveal inbox contents.*

Tapping an item in a navigation drawer uses a top level transition to move between destinations

*Illustration: Chat and Mail options in navigation both produce swift transitions.*

A navigation rail uses a top level transition

### Enter and exit

This pattern is used to introduce or remove a component on the screen. Components can enter and exit within the screen bounds, like a dialog appearing over an app. They can also enter and exit by crossing the screen bounds, like a navigation drawer or bottom sheet that slides on and off screen.

#### Within screen bounds

- Commonly used with: FABs, dialogs, menus, snackbars, time pickers and tooltips

- Read more: Guidelines

Android components expand and collapse along the x or y axis as they enter and exit. Scale and z-axis motion is avoided since they imply elevation change, which doesn't match M3's reduced elevation model.

iOS components uniformly scale as they enter and fade out to exit.

*Illustration: Message to permanently delete an email pops up without elevation for both Android and iOS.*

- Android enter and exit transitions

- iOS enter and exit transitions

The direction a component enters is informed by their location on screen, expanding away from the device edge. A menu at the top of the screen expands downwards, and a snackbar at the bottom of the screen expands upwards.

*Illustration: Image menu in upper right corner expands downward.*

A menu at the top of the screen expands downwards as it enters

*Illustration: A snackbar alert pops up from bottom of inbox screen and FAB emerges from lower right.*

A snackbar and FAB use an enter and exit transition

#### Beyond screen bounds

- Commonly used with: App bars, banners, navigation bar, navigation rail, navigation drawer, and sheets

- Read more: Guidelines

Android components expand and collapse along the x or y axis as they slide on and off screen. This emphasizes their shape, making an otherwise simple transition more expressive.

iOS components slide on and off screen without changing shape.

*Illustration: Android and iOS demonstrations of navigation emerging from left edge and new message alert emerging from top edge.*

- Android enter and exit transitions

- iOS enter and exit transitions

Components like a side sheet can also enter and exit at the same elevation as the main content. Coplanar sheets shrink the available area for content.

*Illustration: Selection of comments icon shrinks the main draft field.*

A coplanar side sheet uses an enter and exit transition

Components can enter and exit from beyond the screen bounds based on a scroll gesture. This allows for more screen space to browse.

*Illustration: Top Stories header disappears as user scrolls deeper into news.*

A top app bar slides off and on screen during a scroll

*Illustration: Scrolling lower through photos hides navigation, saving room for browsing.*

A navigation bar slides off and on screen during a scroll

The location components enter and exit help establish a coherent spatial model of an app:

- A notification enters from the top indicating the notification drawer can also be pulled down from the top

- A nav drawer enters from the left helping users understand where it's located when it's off screen

- A bottom sheet and the keyboard enters from the bottom of the screen. This is a sensible default location for sheets to enter since the bottom of the screen is easiest to reach.

*Illustration: Email notification emerges from top of screen, navigation emerges from left, and keyboard enter from below, all in sequence.*

The direction of enter and exit transitions help establish a coherent spatial model

### Skeleton loaders

This pattern is used to transition from a temporary loading state to a fully loaded UI.

- Read more: Guidelines

Skeleton loaders are UI abstractions that hint at where content will appear once it's loaded. They're used in combination with other transitions to reduce perceived latency and stabilize layouts as content loads.

*Illustration: Music app is selected, producing a skeleton soon populated by individual music items in each corresponding outline.*

A skeleton loader is used after an app launches to indicate content is loading

Skeleton loaders have a subtle pulsing animation to indicate indeterminate progress. It starts at the top left of the screen and moves down to the bottom right.

Once content is loaded, it quickly fades in on top of the skeleton loader.

A pulsing animation indicates indeterminant loading

Content quickly fades in once it's loaded
