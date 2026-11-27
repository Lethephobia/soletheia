# Design for watches — Styles

[Official article](https://m3.material.io/foundations/watches/styles) · [Topic index](../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

### Resources

| Type | Resource |
| --- | --- |
| Design | M3 Expressive on Wear OS |
| Typography for Wear OS |  |
| Color for Wear OS |  |
| Motion for Wear OS |  |
| Implementation | Android Developers: Wear OS |
| Jetpack Compose for Wear OS |  |

### Typography

GM3 Expressive adds two type styles specially designed for watches. More on the type scale for Wear OS

#### Numerals

Numeral text styles display numbers, usually only a few digits at a time. This text can take on more expressive properties at larger display sizes without the accommodations usually required by text that must be localized.

*Illustration: A watch face with an indication for the numeral text style used to show the time.*

- Numeral Large

#### Arc text

Arc text is specially designed for text following a curved path on a round screen, such as page titles, confirmation overlays, or a call to action. It optimizes character spacing for text displayed along a curve at the top or bottom of a round screen.

*Illustration: A close-up of a watch face with arc text showing “check your phone” hugging the bottom bevel of a round screen.*

- Arc Large

### Color

Material for Wear OS provides a custom color system to create vibrant experiences and clear visual hierarchy.

#### Build from black

Watches are designed with a black background, instead of the tinted background that phones use.

*Illustration: 2 watch screens showing sleeping app and a number picker.*

Watches use a black background to conserve battery

#### Color roles

Since watches are used throughout the day, color   tokens  Design tokens are the building blocks of all UI elements. The same tokens are used in designs, tools, and code.   More on tokens   for Wear OS are specifically tailored for dark themes in low-light environments and light themes for daylight environments.

More on color roles for Wear OS

*Illustration: 3 examples of “Accept” and “Decline” buttons that are legible.*

**Do**

Buttons with (2) on primary on (1) primary and (4) on primary container on (3) primary container stay legible as the contrast level changes

*Illustration: Buttons with (2) primary dim on (1) primary or (4) primary dim on (3) primary container become illegible as contrast levels shift*

**Don’t**

Buttons with (2) primary dim on (1) primary or (4) primary dim on (3) primary container become illegible as contrast levels shift

#### Recommended color combinations for Wear OS

Below are some common color pairings that can help establish priority, function, and elevation.

- Use primary dim to highlight important elements and tertiary to provide standout feedback, such as tap responses

- When the main action isn't clear, use tertiary and primary for main actions and secondary container for complementary actions

- Use secondary and primary container to show two equally important options or containers, while maintaining contrast

*Illustration: Three buttons, with the center one in Primary and side ones in Primary Dim.*

- Primary

- Primary dim

*Illustration: A number pad with most keys in Primary Dim and the pressed key in Tertiary.*

- Primary dim

- Tertiary

*Illustration: Call button in tertiary color, open button in primary color and open on phone button in secondary-container.*

- Tertiary

- Primary

- Secondary container

*Illustration: accept button in primary and delete button in primary container.*

- Primary

- Tertiary

- Primary container

*Illustration: Plus button in primary color, date button is in tertiary color and appointment summary is in primary container color.*

- Primary dim

- Tertiary dim

*Illustration: Bicycle button in primary, weight button in tertiary dim.*

- Primary

- Tertiary dim

### Motion and transitions

Expressive motion makes interactions feel more alive, fluid, and natural. Use transitions give intuitive feedback to show how an app works, such as standard patterns for changes in state or hierarchy.

More on shape and motion for Wear OS

*Illustration: A settings screen scrolling through options.*

Use expressive motion to show items selected

### Haptics

Haptics are tactile effects used to grab a person’s attention for something important, or add emphasis to an interaction on the screen. You can use haptics to provide responsive feedback to scrolling and selecting items from a list, or controlling volume.

Use system-defined patterns and tokens (when available) to reinforce interaction expectations. Synchronize haptics with UI motion and sound to provide richer feedback.

- Use stronger haptics for key interactions, such as a payment confirmation

- Use subtler haptics for precision interactions, such as scrolling through a list

More on haptics for Wear OS

*Illustration: 2 watch faces with lines indicating haptics for a payment being accepted and scrolling through notifications.*

Use stronger haptics for key interactions and subtler feedback for precision interactions
