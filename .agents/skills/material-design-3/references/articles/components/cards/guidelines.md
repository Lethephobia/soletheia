# Cards — Guidelines

[Official article](https://m3.material.io/components/cards/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: 3 variants of cards: elevated, filled, and outlined.*

### Usage

Use a card to display content and actions on a single topic.

Cards should be easy to scan for relevant and actionable information.

Elements like text and images should be placed on cards in a way that clearly indicates hierarchy.

*Illustration: Example card containing an image, title, text, and button.*

Cards can display content and actions on a single topic

Cards can serve as entry points into deeper levels of detail or navigation, such as a music album or details on an upcoming vacation.

*Illustration: Example world tour card.*

Card text and image show a clear hierarchy

*Illustration: Card displaying connected details about a world tour.*

Use cards to display related information on a single subject

Cards can be displayed together in a grid, vertical list, or   carousel  Carousels show a collection of items that can be scrolled on and off the screen.   More on carousels  .

*Illustration: 4 cards together in a grid layout.*

**Do**

Cards can be shown together

*Illustration: 5 albums in a vertical list of cards.*

**Don’t**

Don't force content into cards when spacing, headlines, or dividers would create a simpler visual hierarchy

There are three card variants:

- Elevated Elevated cards have a drop shadow, providing more separation from the background than filled cards, but less than outlined cards

- Filled Filled cards provide subtle separation from the background. This has less emphasis than elevated or outlined cards.

- Outlined Outlined cards have a visual boundary around their container. This can provide greater emphasis than the other types.

Each provides the same legibility and functionality, so the variant you use depends on style alone.

*Illustration: 3 variants of cards.*

- Elevated card

- Filled card

- Outlined card

*Illustration: Example elevated card.*

Elevated cards have a drop shadow, providing more separation from the background than filled cards, but less than outlined cards

*Illustration: Example filled card.*

Filled cards provide subtle separation from the background. This has less emphasis than elevated or outlined cards.

*Illustration: Example outlined card.*

Outlined cards have a visual boundary around the container. This can provide greater emphasis than the other variants.

### Anatomy

The card container is the only required element in a card. Card layouts can vary to support the kinds of content they contain. Below is a common configuration of elements.

*Illustration: Diagram labeling the 6 parts of card anatomy.*

- Container

- Image

- Button

- Supporting text

- Subhead

- Headline

#### Container

Card containers hold all card elements. Their size is determined by the space those elements occupy. Card elevation is expressed by the container.

The card container is the only required element of a card. All other elements are optional.

*Illustration: 3 card containers with various elements: 1 with all elements except a button. 1 with a container, headline, supporting text, button. 1 with a container, headline, supporting text, 2 buttons.*

Card size is determined by the elements it contains

#### Content blocks

Card contents are grouped into blocks. Content can have different levels of visual emphasis depending on importance.

Card layouts vary to support the kinds of content they contain.

*Illustration: Diagram of card content blocks.*

Cards can contain a headline, subhead, supporting text, media, and actions

#### Dividers

Dividers can separate regions in cards or indicate areas of a card that can expand.

*Illustration: A divider running the entire width of the card.*

1. Use full-width dividers for content that can be expanded

*Illustration: An inset divider indented from the edge of card.*

1. Use inset dividers, which don’t run the full width of a card, to separate related content

#### Media

Thumbnail
Cards can include thumbnails for an avatar or logo.

Image
Cards can include photos, illustrations, and other graphics, such as weather icons.

Video
Cards can include video.

*Illustration: A mobile chat app with: 5 cards with images, 1 card with a thumbnail avatar, and 1 card with a video.*

Cards can contain thumbnails, images, and video

#### Text

Headline
Headline text often communicates the subject of the card, such as the name of a photo album or article.

Subhead
Subheads are smaller text elements, such as an article byline or a tagged location.

Supporting text
Supporting text includes body content, such as an article summary or a restaurant description.

*Illustration: card container with several elementsA tablet email app with an email summary card with multiple text elements.*

Headline, subhead, and supporting text in a card

##### Layering text, icons, and images

It isn’t recommended to place text or icons on images. If it’s necessary, ensure the background image provides sufficient contrast for the text to meet   accessibility  Accessible design makes products usable for people with all kinds of abilities.   More on accessibility   standards.

Add a translucent scrim or bounding shape beneath the text or icon to help ensure proper contrast.

*Illustration: Layered text contrasts with the background image.*

**Caution**

Ensure that text on images meets accessible contrast standards

*Illustration: Icon within a bounding shape, placed on an image.*

**Caution**

When placing text or icons on images, consider using a bounding shape to ensure proper contrast

#### Actions

##### Primary action area

Cards can be one large touch target triggering an expanded detail screen.

*Illustration: The action area of a card contains rich media and supporting text.*

Cards can include a primary action area that expands into a full-screen view

Buttons
Cards can include   buttons  Buttons let people take action and make choices with one tap.   More on buttons   for actions such as Learn more or Add to cart.

Icon buttons
Cards can include   icon buttons  Icon buttons help people take minor actions with one tap.   More on icon buttons   for actions such as Save, Heart, or Leave a 4-star review.

Selection controls
Cards can also include   chips  Chips help people enter information, make selections, filter content, or trigger actions.   More on chips  ,   sliders  Sliders let users make selections from a range of values.   More on sliders  ,   checkboxes  Checkboxes let users select one or more items from a list, or turn an item on or off.   More on checkboxes  , and other selection controls.

Linked text
There can be a link in the supporting text on a card.

*Illustration: Supplemental text and actions at the top and bottom of the card.*

Cards can include multiple action areas containing buttons, links, and other controls

*Illustration: Album card with an option to give a star rating.*

Cards can contain icon buttons like stars to rate content

*Illustration: Card to purchase tickets with choice chips for 3 event times.*

Cards can contain choice chips in the action area

*Illustration: Card with slider to control a song’s volume.*

Cards can contain a slider control in the action area

Overflow menu
Overflow menus contain related actions. They are typically placed in the upper-right or lower-right corner of a card.

*Illustration: 2 cards: 1 with an overflow menu in the upper-right corner, the other with it in the lower right.*

Overflow menus are usually located in the upper-right or lower-right corner of a card

### Cards in a collection

Multiple cards can be grouped together into collections displayed in a grid,   list  Lists are continuous, vertical indexes of text and images.   More on lists  , or   carousel  Carousels show a collection of items that can be scrolled on and off the screen.   More on carousels  .

By default, cards in a collection are coplanar. They share the same resting elevation unless they're picked up or   dragged  A dragged state communicates when a user presses and moves an element.   More on dragged state  .

*Illustration: 9 cards in a grid layout.*

Multiple cards can be grouped into collections with a shared resting elevation

##### Filtering and sorting

Card collections can be filtered in a variety of ways, including by date or alphabetical order. If a collection can be filtered, the filter must apply to each card in the collection.

Filter or sorting options should be placed outside of the card collection.

*Illustration: A sort-by-date option placed above a card collection.*

Card collections can be filtered in a variety of ways, including by date:
1. A sort-by-date option is placed outside of the card collection

Organize card collections so that they'e easy to use. Their   layout  Layout is the visual arrangement of elements on the screen.   More on layout   affects how they are perceived.

*Illustration: A template for an 8-card collection layout.*

Place cards in a collection in a straightforward, easy-to-use manner

#### Grid

Cards can be displayed together in a grid.

*Illustration: A set of 4 cards in a grid.*

Cards displayed in a grid

The default grid can be customized in code to show cards in staggered or mosaic grids.

*Illustration: 5 menu item cards in a mosaic grid.*

Custom mosaic grid

*Illustration: 4 menu item cards in a staggered grid.*

Custom staggered grid

#### Vertical list

Cards can be displayed together in a vertical list.

*Illustration: 3 cards in vertical list.*

Cards can be shown in a vertical list

#### Carousel

Cards can be displayed together in a horizontal row or   carousel  Carousels show a collection of items that can be scrolled on and off the screen.   More on carousels  .

*Illustration: 3 event reservation cards in a horizontal row.*

Cards displayed together in a horizontal row or carousel

### Adaptive design

As cards scale to adapt to different breakpoints, their position and alignment can also change.

Cards and their elements can align left, right, or center as the layout scales.

*Illustration: 2 cards on a mobile screen row expand to 4 cards on a tablet screen row.*

Card position and alignment changes as the screen size changes

#### Ergonomics

Adjust the   layout  Layout is the visual arrangement of elements on the screen.   More on layout   of cards to meet the ergonomic needs of large screens.

For example, a horizontally-oriented card in a   compact breakpoint  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints   may become a larger, vertically-oriented card in an   expanded breakpoint  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints  , with more space for images and text on the larger screen.

*Illustration: Card sizes change from mobile to tablet, with larger images in the tablet layout.*

Adjust the card layout so content remains the main focus on large screens

#### Visual presentation

To adjust the presentation of content-focused components, begin with spacing.

Allow components like   lists  Lists are continuous, vertical indexes of text and images.   More on lists  , cards, and images to optimize space while filling the region of a screen that suits a device breakpoint’s ergonomic needs.

*Illustration: 2 cards with optimized space: 1 narrow rectangle, 1 wide square.*

Spacing adjusts for components such as cards, lists, and images

*Illustration: 2 examples of the same card: 1 vertical with an image at the top, 1 horizontal with an image on the left.*

Example of the same card with two different orientations and element positioning

#### Column-based layouts

In mobile layouts, components such as   lists  Lists are continuous, vertical indexes of text and images.   More on lists   or cards are stretched to fit the full width of the screen without compromising visual quality or user experience. When designing for large screens with an   expanded breakpoint  Window widths 840dp to 1199dp, such as a tablet or foldable in landscape orientation, or desktop.   More on expanded breakpoints  , use multiple columns to display content.

Avoid extending UI elements across the screen when possible. On larger screens, rearrange groups of related cards into horizontal rows or   carousels  Carousels show a collection of items that can be scrolled on and off the screen.   More on carousels  , to allow for better content organization.

*Illustration: 3 related cards in a carousel.*

When designing for large screens, use multiple columns to display content

#### Small screens

On smaller screens with the   compact breakpoint  Window widths smaller than 600dp, such as a phone in portrait orientation.   More on compact breakpoints  , consider swapping cards for   lists  Lists are continuous, vertical indexes of text and images.   More on lists  , which can display images and text in a more compact form.

Make sure that controls, actions, and other component-specific elements are maintained.

*Illustration: Cards on a large screen adapt to a list on a small mobile screen.*

Certain devices or user contexts require different components to meet platform expectations

### Behavior

#### Expanding

Cards can use a container transform transition pattern to reveal additional content. Reserve this pattern for hero moments that are meant to be expressive.

*Illustration: An album card expands to fill the screen and shows additional related content.*

A card expands to fill the full screen using a parent-child transition

*Illustration: A card expands, showing all content at once.*

**Do**

Expand a card to reveal information

*Illustration: A card expands, internally scrolling to only show some information.*

**Don’t**

Don’t scroll within a card to reveal information

#### Navigation

Cards can use a forward and backward transition pattern to navigate between screens at consecutive levels of hierarchy. This pattern has a simpler motion style compared to container transform, which makes it suitable for common navigation transitions.

*Illustration: Card interaction transitioning to full screen.*

Cards can use a forward and backward transition pattern to navigate between screens

#### Gestures

##### Swipe

A swipe   gesture  Gestures are all the ways people interact with UI elements using touch.   More on gestures   can be performed on a single card at a time, anywhere on that card.

It can be used to:

- Dismiss a card

- Change the state States show the interaction status of a component or UI element. More on states of a card, such as flagging or archiving it

*Illustration: A card with 1 assigned swipe: to heart the entire card.*

**Do**

A card should only have one swipe action assigned to it

*Illustration: A card with an image carousel and a swipe motion to heart only the bottom text on the card.*

**Don’t**

Cards shouldn’t contain content that can be swiped, such as an image carousel or pagination. Also, swipe gestures shouldn’t cause portions of cards to detach upon swiping.

##### Pick up & move

The pick-up-and-move   gesture  Gestures are all the ways people interact with UI elements using touch.   More on gestures   allows users to move and reorder cards in a collection.

*Illustration: A card is elevated above all other cards when moved.*

**Do**

When moving a card, increase its elevation

*Illustration: A moved card bumps other cards around, and isn’t elevated above them.*

**Don’t**

Don’t let cards bump other elements out of the way. When a card is picked up, it appears in front of all elements, except app bars and navigation.

##### Scrolling

Card content that’s taller than the maximum card height is truncated and doesn’t scroll, but can be displayed by expanding the height of a card.

A card can expand beyond the maximum height of the screen, in which case the card scrolls within the screen.

*Illustration: Scrolling a page with an expanded card.*

check Do On a mobile device, cards can expand to reveal more content, scrolling within the screen. Content within cards doesn’t scroll.

*Illustration: Expanded card on mobile with internal scrolling.*

**Don’t**

On a mobile device, cards can't internally scroll, as it could cause two scroll bars to be displayed

##### Scrolling on desktop

On a desktop device, card content can expand and scroll within a card.

*Illustration: Expanded card on desktop with internal scrolling.*

On a desktop, content can expand and scroll within a card
