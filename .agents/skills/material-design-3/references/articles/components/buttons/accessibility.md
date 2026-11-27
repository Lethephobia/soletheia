# Buttons — Accessibility

[Official article](https://m3.material.io/components/buttons/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to do the following with assistive technology:

- Use a button to perform an action

- Navigate to and activate a button

### Interaction & style

#### Color contrast

Enabled buttons need a 3:1 contrast ratio with the background to meet accessibility best practices.

This is measured from the container for elevated, filled, and tonal button styles, and the label text for outlined and text button styles.

*Illustration: Diagram of color contrast ratios for buttons.*

Higher contrast helps differentiate elements

#### 200% text size

Avoid excessive text wrapping or truncation by choosing concise strings.

On Android, button labels should be kept concise enough to fit within two lines after the text size is increased to 200%. If a button label exceeds this limit and gets truncated, provide an alternative way to access the full content in a single tap.

*Illustration: 200% text size on a mobile screen. The overly long button text wraps to a second line: “Download playlist for offline access”.*

**Caution**

Avoid excessive text wrapping or truncation by choosing concise strings

#### Rapid clicks

On the web, you can use a modified motion curve to avoid resonant effects from overlapping animations. This provides a smoother experience for interactions where you anticipate multiple clicks or taps in succession.

*Illustration: A media player where the “next track” button is clicked rapidly, and is transformed with a smooth motion effect.*

Use the modified motion curve if rapid click or pointer interactions are expected

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Navigate to a button |
| Space or Enter | Activate a button |

### Labeling elements

The   accessibility  Accessible design makes products usable for people with all kinds of abilities.   label for a button should match the visible label text on the button such as Done, Send, or Reply.

It can contain extra contextual information if necessary.

*Illustration: Accessibility tags for a text-only button.*
