# Tooltips — Guidelines

[Official article](https://m3.material.io/components/tooltips/guidelines) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

*Illustration: A plain tooltip labeling a button, and a rich tooltip announcing new settings available.*

Plain and rich tooltips serve different purposes

### Usage

A tooltip provides additional context for a UI element.

Plain tooltips
Plain tooltips briefly describe a UI element. They're best used for labelling UI elements with no text, like icon-only   buttons  Buttons let people take action and make choices with one tap.   More on buttons   and fields.

Rich tooltips
Rich tooltips provide additional context about a UI element. They can optionally contain a subhead, buttons, and hyperlinks.

Rich tooltips are best used for longer text like definitions or explanations.

*Illustration: 2 variants of tooltips.*

- Plain tooltip

- Rich tooltip

*Illustration: Plain tooltip labeling an icon-only button in Google Meet as "Present now".*

**Do**

Use plain tooltips to label icon-only buttons

*Illustration: Button with an icon and label text saying "Edit". It has a plain tooltip on hover that also says "Edit".*

**Don’t**

Plain tooltips aren't needed when the UI element already has label text

*Illustration: Rich tooltip describing a new button for adding people. It has a subhead, description, and a button to learn more.*

**Do**

Use rich tooltips to provide extra information and actions about a UI element or new feature

*Illustration: Rich tooltip explaining that an action is destructive and permanently deletes files.*

**Don’t**

Don't hide critical information within tooltips as it’s easy to miss. Use an interruptive dialog instead.

### Anatomy

#### Plain tooltip

*Illustration: 2 elements of a plain tooltip.*

- Container

- Supporting text

#### Supporting text

*Illustration: Plain tooltip for an icon-only button shaped like a gear. The tooltip text is "Settings".*

**Do**

Briefly describe a UI element

*Illustration: Plain tooltip for the account switcher. The supporting text includes the user's name and email address on new lines.*

**Caution**

Avoid wrapping text to multiple lines or including many pieces of information

#### Rich tooltip

*Illustration: 4 elements of a rich tooltip.*

- Subhead (optional)

- Container

- Supporting text

- Text button (optional)

#### Subhead (optional)

Keep subheads brief, ideally to one line. They should summarize or describe the message of the   rich tooltip  Rich tooltips provide additional context about a UI element. They can optionally contain a subhead, buttons, and hyperlinks.  .

Subheads are important to include when the rich tooltip appears automatically, like when the page loads.

*Illustration: Rich tooltip with a brief subhead, supporting text, and a text button.*

**Do**

Summarize the message in a few words

*Illustration: Rich tooltip with a subhead wrapping to multiple lines.*

**Don’t**

Avoid wrapping to more than one line

#### Text buttons (optional)

Rich tooltips can have up to two text   buttons  Buttons let people take action and make choices with one tap.   More on buttons  . These should be brief and relevant to the message in the supporting text.

Keep buttons short so they can be side by side. Avoid stacking them when possible.

*Illustration: Rich tooltip with 2 buttons stacked on each other.*

**Caution**

Avoid stacking buttons

### Placement

#### Plain tooltips

By default, plain tooltips are positioned directly above the parent element.

- If there's a visual boundary, like a button, the distance is 4dp

- If there's no visual boundary, like with text baselines, the distance is 8dp

If the element is in an   app bar  App bars contain page navigation and information at the top of a screen.   More on app bars  , the plain tooltip appears below the element at the same distance.

*Illustration: Plain tooltip appearing 4dp below a button with a clear visual boundary.*

Plain tooltip with a 4dp distance between the target and tooltip

#### Rich tooltips

By default, rich tooltips are positioned to the bottom right of the parent element. They adjust position to avoid going off screen. Tooltips shouldn't cover the parent element.

Dynamic positioning
The position of the tooltip adjusts in increments of 8dp to avoid going off-screen.

Desktop placement
On desktop, tooltips may appear centered below the parent element and remain visible while moving within the target region.

*Illustration: A rich tooltip in 4 different corners. It changes position to remain fully on screen.*

Four different rich tooltip locations based on dynamic positioning

### Behavior

To show a tooltip,   hover  A hover state communicates when a user has placed a cursor above an interactive element.   More on hover state   on the parent element on desktop, or tap and hold the element on mobile. Persistent   rich tooltips  Rich tooltips provide additional context about a UI element. They can optionally contain a subhead, buttons, and hyperlinks.   only appear when clicked or tapped.

#### Transient by default

Both   plain  Plain tooltips briefly describe a UI element. They're often used for labelling UI elements with no text, like icon-only buttons and fields.   and rich tooltips disappear 1.5 seconds after navigating away from the target region.

Triggering a new tooltip immediately closes any other open tooltip.

*Illustration: Hovering and moving from a button with a plain tooltip.*

Tooltips disappear after a 1.5 second delay when no other element is hovered

*Illustration: 2 buttons both showing plain tooltips at once.*

**Don’t**

Only display one tooltip at a time

#### Persistent rich tooltips

Persistent rich tooltips appear when either:

- The parent element is clicked

- The page loads and a new feature is being explained

Persistent rich tooltips remain active even when leaving the target region. They only disappear once a person interacts with another UI element. Hovering doesn't trigger the tooltip.

When appearing on page load, the tooltip can introduce and explain new features on various parent elements.

Avoid using persistent rich tooltips on icon buttons.

*Illustration: Persistent rich tooltip about a new sharing feature in the Photos app. The button says "Learn more.”*

**Don’t**

Don’t use a persistent rich tooltip on icon buttons
