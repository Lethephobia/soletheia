# Time pickers — Specs

[Official article](https://m3.material.io/components/time-pickers/specs) · [Topic index](../../../components.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Expressive variants

Scroll time picker was added in the expressive update. Input and dial time pickers have updated visuals.

*Illustration: Three expressive variants: scroll, input, and dial time pickers.*

- Scroll time picker

- Input time picker

- Dial time picker

### Baseline variants

Baseline variants for input time picker and dial time picker are no longer recommended. Jump to baseline time picker specs

*Illustration: Baseline versions of input and dial time picker.*

Baseline time pickers are no longer recommended:
1. Input time picker
2. Dial time picker

| Variant | M3 | M3 Expressive |
| --- | --- | --- |
| Scroll time picker | -- | Available |
| Input time picker | Available | Available |
| Dial time picker | Available | Available |

### Configurations

#### Behavior: Inline or modal

Expressive scroll and input time pickers can be placed inline with page content. Baseline input time pickers are only available as modal.

##### Scroll time picker

*Illustration: Inline and modal scroll time pickers. Modal has text buttons for OK and Cancel.*

- Inline

- Modal

##### Input time picker

*Illustration: Inline and modal input time pickers. Modal has text buttons for OK and Cancel.*

- Inline

- Modal

##### Dial orientation: horizontal or vertical

*Illustration: Comparing vertical and horizontal dial time pickers.*

- Vertical layout (default on mobile)

- Horizontal layout

##### Time length: 12-hour or 24-hour

24-hour time pickers don’t have the AM or PM buttons, so are have a smaller width when modal. Dial time pickers have an outer dial for 0 to 11, and an inner dial for 12 to 23.

###### Scroll time picker

*Illustration: 2 24-hour scroll time pickers with vertical and horizontal layouts.*

- Inline

- Modal

###### Dial time picker

*Illustration: 2 24-hour dial time pickers with vertical and horizontal layouts.*

- 24h dial in vertical layout (default on mobile)

- 24h dial in horizontal layout

###### Input time picker

*Illustration: 12-hour and 24-hour input time pickers.*

- Inline

- Modal

| Category | Configuration | M3 | M3 Expressive |
| --- | --- | --- | --- |
| Behavior | Inline | Available (input only) | Available (input & scroll only) |
|  | Modal | Available | Available |
| Time length | 12-hour, 24-hour | Available | Available |
| Dial orientation | Horizontal, vertical | Available | Available |

### Tokens & specs

Select a component variant below to see its elements, attributes, tokens, and their values. Learn more about design tokens

Close

### Anatomy

#### Scroll time picker

*Illustration: Diagram identifying the 4 elements of a scroll time picker.*

- Scroll field

- Separator

- Period selector

- Input mode toggle

#### Input & dial time picker

*Illustration: Diagram identifying the 13 elements of a dial and input time picker.*

- Scroll field

- Selected active value

- Separator

- Container

- Toggle label button

- Period selector label text

- Clock dial selector center

- Clock dial selector track

- Text buttons

- Icon button

- Clock dial selector container

- Clock dial label text

- Clock dial container

### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

#### Scroll time picker color

*Illustration: Side-by-side light and dark diagrams identifying the 9 different color elements of a scroll time picker.*

Scroll time picker color roles used for light and dark themes:

- Surface container lowest

- On surface

- On surface

- Outline

- Primary container

- On primary container

- Surface container lowest

- On surface variant

- On surface variant

#### Dial & input time picker color

*Illustration: Side-by-side light and dark themed diagrams identifying the 13 different color elements of a dial and input time picker.*

Dial and input time picker color roles used for light and dark themes:

- Primary

- Primary

- On surface

- Surface container lowest

- Primary container

- On primary container

- Surface container lowest

- On surface variant

- Surface container lowest

- On surface

- Primary

- On surface variant

- Primary

### States

*Illustration: Digram showing the 4 interactive states of a time picker, in both light theme and dark theme.*

States for scroll (default), text input, and AM/PM buttons:

- Enabled

- Hovered

- Focused

- Pressed

- Disabled

- Error

*Illustration: Digram showing the 3 interactive states of a time picker’s clock dials, in both light and dark theme.*

States for clock dials:

- Enabled

- Hovered

- Focused

### Measurements

#### Inline time picker (input & scroll)

*Illustration: Diagram of scroll time picker measurements.*

Scroll time picker padding and size measurements

#### Modal time picker (input & scroll)

*Illustration: Diagram of input time picker measurements.*

Input time picker padding and size measurements

#### Dial time picker (vertical)

*Illustration: Diagram of vertical dial time picker measurements.*

Vertical dial time picker padding and size measurements

#### Dial time picker (horizontal)

*Illustration: Diagram of horizontal dial time picker measurements.*

Horizontal dial time picker padding and size measurements

### Baseline

#### Tokens & specs

Select a token set to view in the table's menu. Baseline time picker token sets are organized into dial and input sets. Learn more about design tokens

Close

### Configurations

Vertical and horizontal orientation for dial time picker is the same for expressive and baseline.

##### 24-hour dial time picker

*Illustration: 2 24-hour baseline time picker dials with vertical and horizontal layouts.*

- 24h dial in vertical layout (default on mobile)

- 24h dial in horizontal layout

##### 12-hour and 24-hour input time pickers

*Illustration: Compare 12-hour and 24-hour baseline time picker inputs.*

- 12h input

- 24h input

#### Anatomy

##### Input time picker

*Illustration: Diagram identifying the 10 elements of a baseline input time picker.*

- Headline

- Time input field separator

- Container

- Period selector container

- Period selector label text

- Text buttons

- Icon button

- Time input field supporting text

- Time input field label text

- Time input field container

##### Dial time picker

*Illustration: Diagram identifying the 14 elements of a baseline dial time picker.*

- Headline

- Time selector separator

- Container

- Period selector container

- Period selector label text

- Clock dial selector center

- Clock dial selector track

- Text buttons

- Icon button

- Clock dial selector container

- Clock dial label text

- Clock dial container

- Time selector label text

- Time selector container

#### Color

Color values are implemented through   design tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens  . For design, this means working with color values that correspond with tokens. For implementation, a color value will be a token that references a value. Learn more about design tokens

##### Input time picker color

*Illustration: Side-by-side light and dark diagrams indicating the 13 different color elements of a time picker input.*

Input time picker color roles used for light and dark themes:

- On surface variant

- On surface

- Surface container highest

- On surface

- Tertiary container

- On tertiary container

- Surface container high

- Outline

- On surface

- Primary

- On surface variant

- On primary container

- Primary container

##### Dial time picker color

*Illustration: Side-by-side light and dark diagrams identifying the 17 different color elements of a baseline dial time picker.*

Dial time picker color roles used for light and dark themes:

- On surface variant

- On surface

- Surface container highest

- On surface

- Tertiary container

- On tertiary container

- Surface container high

- Outline

- On surface

- Primary

- On primary

- Primary

- On surface variant

- On surface

- Surface container highest

- On primary container

- Primary container

#### States

*Illustration: Digram showing the 4 interactive states of a time picker, in both light theme and dark theme.*

- Enabled

- Hover

- Focus

- Pressed

States specs can be found in the token module above

#### Measurements

##### Input time picker

*Illustration: Diagram of time picker input measurements.*

Time picker input padding and size measurements

| Element | Attribute | Value |
| --- | --- | --- |
| Container | Width | Dynamic |
| Height | Dynamic |  |
| Headline alignment | Left |  |
| Top/bottom padding | 24dp |  |
| Left/right padding | 24dp |  |
| Time input field container | Width | 96dp |
| Height | 72dp |  |
| Period selector container | Width | 52dp |
| Height | 72dp |  |

##### Dial time picker (vertical)

*Illustration: Diagram of baseline vertical dial time picker measurements.*

Vertical dial time picker padding and size measurements

| Element | Attribute | Value |
| --- | --- | --- |
| Container | Width | Dynamic |
| Height | Dynamic |  |
| Headline alignment | Left |  |
| Top/bottom padding | 24dp |  |
| Left/right padding | 24dp |  |
| Time selector container | Width | 96dp |
| Width (24h vertical) | 114dp |  |
| Height | 80dp |  |
| Period selector container | Width (vertical layout) | 52dp |
| Height (vertical layout) | 80dp |  |
| Width (horizontal layout) | 216dp |  |
| Height (horizontal layout) | 38dp |  |
| Clock dial container | Size | 256dp |
| Clock dial selector handle | Size | 48dp |
| Clock dial selector center | Size | 8dp |
| Clock dial selector track | Width | 2dp |

##### Dial time picker (horizontal)

*Illustration: Diagram of baseline horizontal dial time picker measurements.*

Horizontal dial time picker padding and size measurements

| Element | Attribute | Value |
| --- | --- | --- |
| Container | Width | Dynamic |
| Height | Dynamic |  |
| Headline alignment | Left |  |
| Top/bottom padding | 24dp |  |
| Left/right padding | 24dp |  |
| Time selector container | Width | 96dp |
| Width (24h vertical) | 114dp |  |
| Height | 80dp |  |
| Period selector container | Width (vertical layout) | 52dp |
| Height (vertical layout) | 80dp |  |
| Width (horizontal layout) | 216dp |  |
| Height (horizontal layout) | 38dp |  |
| Clock dial container | Size | 256dp |
| Clock dial selector handle | Size | 48dp |
| Clock dial selector center | Size | 8dp |
| Clock dial selector track | Width | 2dp |
