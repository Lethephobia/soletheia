# Side sheets — Accessibility

[Official article](https://m3.material.io/components/side-sheets/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to dismiss the side sheet using assistive technology.

### Interaction & style

Material requires that a close affordance, such as a close   icon button  Icon buttons help people take minor actions with one tap.   More on icon buttons  , is always present within a side sheet.

*Illustration: Side sheet correctly designed with close icon in upper right corner.*

**Do**

A close icon button makes the side sheet easy to dismiss

*Illustration: Side sheet incorrectly designed with no close icon button.*

**Don’t**

Without a close icon button, people can’t predict the opening and closing flow of side sheets, or know if the sheet is transient or permanent

### Initial focus

Actions within a side sheet can be   focused  A focused state communicates when a user has highlighted an element, using an input method such as a keyboard or voice.   More on focused state   by tab order using a keyboard or switch control.

*Illustration: Side sheet diagram showing the focus order of headline, close, save, cancel.*

Visible focus shown on the available actions within a side sheet:

- Headline

- Close

- Cancel

- Save

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab | Focus lands on (non-disabled) icon button |
| Space or Enter | Activates the (non-disabled) icon button |

### Labeling

The accessibility role for a side sheet is Dialog.

*Illustration: Side sheet showing the accessibility role as dialog.*

The role for side sheets is Dialog
