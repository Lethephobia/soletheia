# Design for immersive XR — Interaction

[Official article](https://m3.material.io/foundations/xr/design/interaction) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

XR interactions should be flexible, comfortable, and intuitive. People expect to interact with digital objects just like they do with physical ones.

*Illustration: XR Google Maps switches from a floating 2D map to a 3D aerial city view, followed by a hand-gesture navigated restaurant tour.*

A person should be able to switch between hands, eyes, voice, or controllers depending on their posture and preference

### Natural interactions

Natural interactions like gestures allow people to navigate, select, and move content using their hands. Gestures should be:

- Easy to learn

- Follow familiar patterns, such as press, pinch, and swipe on mobile

- Comfortable to use repeatedly

Support one-handed interactions for essential actions. Don’t require large, repetitive arm movements, as they can cause fatigue.

More on Android XR gestures

*Illustration: A person uses their hand to hover on and switch between 3 spatial panels.*

A person can select items by pinching with the index finger and thumb

#### System navigation

People should be able to open a navigation menu anywhere, anytime.

On Android XR, the system-level navigation menu includes:

- Go back: Operates the same as the back gesture on Android phones

- Launcher: Goes to the home screen

- Recents: People can open, close, and switch apps

*Illustration: An animated hand moves its palm up, and pinches the index finger and thumb to open the navigation menu.*

A navigation menu should always be available using a simple gesture, so people don’t get lost

### Multimodal inputs

XR apps should support flexible, multimodal inputs, such as hand and eye tracking, voice, keyboard and mouse, and controllers.

More on Android XR multimodal inputs

#### Hand & eye tracking

Tracking allows people to interact with the virtual world without a controller.

Hand tracking

- Direct: People can touch, grab, or push virtual objects in arm's reach

- Ray-based: A ray, like a laser pointer, extends from the hand to target distant items, then a pinch selects it

Eye tracking

- Enables gaze and dwell interactions

- Looking at an object triggers a hover state

*Illustration: A person uses ray-based hand tracking to move a 3D globe from a table to a credenza. When selected, a highlighted box appears under the globe.*

Distant elements can be moved using hand and eye tracking

#### Voice, keyboard, mouse, & controller inputs

XR apps should also support voice and physical inputs including:

- Voice for hands-free text entry on virtual keyboards

- Voice commands for common actions like Open Settings or Go back

- Mouse & keyboard inputs for precision and text-heavy workflows

- Six degrees of freedom (6DoF) controllers for gaming or complex 3D manipulation

### Motion

In XR, motion sickness can happen when visual cues disconnect from the inner ear's sense of balance.

To keep people comfortable:

- Use standard easing and long duration motion tokens

- Maintain a stable horizon line

- Limit continuous motion. To switch locations, use teleportation or instant jump instead.

- Use tunnel vision or vignetting to reduce the field of view while in motion

*Illustration: A person walking in a spatial environment, with a steady visual horizon.*

**Caution**

Limit use of continuous motion. If required, keep the horizon line stable.

### Feedback

Since virtual objects lack physical resistance, use visual, audio, and sensory feedback to confirm interactions.

#### Visual cues

Use hover icons, focus indicators, ripples, text labels, and elevation changes to show an object’s interaction   state  States show the interaction status of a component or UI element.   More on states  .

To indicate an item is targeted, use spatial elevation or a highlight state.

*Illustration: When a person uses hand tracking to target a 3D model, a focus indicator appears.*

Use visual clues to show when a spatial element is hovered, focused, or selected

#### Spatial audio

Sound emitters can be positioned in 3D space and provide audio confirmation of an action. For example, add a click sound when a button is pressed.

*Illustration: As sound emits from 1 of 4 spheres, a person looks toward the active sphere.*

Spatial audio can help signify where a person should look or that an action was taken

#### Haptics

For controllers, allow people to turn vibration on or off to simulate the feel of touching or grabbing an object.
