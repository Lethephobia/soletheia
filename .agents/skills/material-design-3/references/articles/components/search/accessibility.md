# Search — Accessibility

[Official article](https://m3.material.io/components/search/accessibility) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Use cases

People should be able to use assistive technology to:

- Navigate to and focus on a search bar

- View the hinted search text or persistent label

- Input text and complete a search

- Interact with a list of search suggestions and results

- Clear the input text

### Interaction & style

#### Autosuggest

When search suggestions and results appear, the screen reader must announce the change. This lets people know list items are available for selection.

*Illustration: Hinted search text and autocomplete results on a mobile screen.*

Autocomplete results should be announced by the screen reader

### Initial focus

Initial   focus  A focused state communicates when a user has highlighted an element, using an input method such as a keyboard or voice.   More on focused state   lands on the first interactive element. This is often a leading   icon button  Icon buttons help people take minor actions with one tap.   More on icon buttons   or   text field  Text fields let users enter text into a UI.   More on text fields  . A leading icon button usually activates search directly or opens a navigation component.

*Illustration: Search bar with a focused leading icon.*

Initial focus can land on a leading icon

*Illustration: Search bar with no leading icon. The text field is focused.*

If there’s no leading icon, focus lands on the text field

### Keyboard navigation

| Keys | Actions |
| --- | --- |
| Tab or Shift + Tab | Navigate between interactive elements |
| Space or Enter | Activate the search text field for input |
| Arrows | Navigate between search result items |

### Labeling elements

The hinted search text should be used as the accessibility label describing the search bar.

The role for the input field should be:

- Android: Text field

- iOS: Search field

*Illustration: Search bar with “Label: Search messages” and “Role: Text field”.*

The accessibility label should match the hinted search text

Leading and trailing icon buttons should be labeled according to their accessibility guidance.

*Illustration: A search bar with accessibility labels for its leading icon button and trailing avatar.*

Use icon labels for icon buttons

Search suggestions and results use the list component. Screen readers automatically announce the results as a list.

For accessibility labels, follow the list accessibility guidelines.

*Illustration: A search bar on mobile, showing search results in a list.*

Search suggestions and results are created using lists
