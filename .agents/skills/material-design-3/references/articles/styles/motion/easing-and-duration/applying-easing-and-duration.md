# Easing and duration — Applying easing and duration

[Official article](https://m3.material.io/styles/motion/easing-and-duration/applying-easing-and-duration) · [Topic index](../../../../styles.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

In the expressive update, components and motion now use the motion physics system, which uses springs. Products should migrate to the new system. The easing and duration system is still used for transitions and can be used by teams that haven't yet updated to GM3 Expressive, but is no longer maintained.

### Suggested easing and duration pairs

Choosing the right combination of easing and duration can be complicated. As a simple starting point, these are sensible defaults that will work for most transitions.

| Easing | Duration | Transition type |
| --- | --- | --- |
| Emphasized | 500ms | Begin and end on screen |
| Emphasized decelerate | 400ms | Enter the screen |
| Emphasized accelerate | 200ms | Exit the screen |
| Standard | 300ms | Begin and end on screen |
| Standard decelerate | 250ms | Enter the screen |
| Standard accelerate | 200ms | Exit the screen |

### Easing

In the physical world, objects don’t start or stop instantaneously. Instead, they take time to speed up and slow down. Transitions without easing look stiff and mechanical, while a transition with easing appears more natural.

*Illustration: Motion curve with and without easing.*

- A transition with easing

- A transition without easing

Compared to the utilitarian style of M2, M3 easing is more expressive. Transitions have snappy take offs and very soft landings.

Durations are slightly longer compared to M2. This gives transitions time to come to a gentle rest without feeling abrupt.

*Illustration: Comparison of M2 and M3 easing curves.*

- M2 easing and duration

- M3 easing and duration

#### Choosing an easing set

The Emphasized easing set is recommended for most transitions to capture the style of M3.

The Standard easing set can be used for small utility focused transitions that need to be quick. The Standard set is also a fallback for platforms that don't support Emphasized easing, like iOS and Web.

*Illustration: Expanding card in a note taking app.*

Emphasized easing is used for this full screen transition

*Illustration: Text field selection in an email app.*

Standard easing is used for this Text field transition on Web. The simple style fits the utility of this component.

#### Choosing an easing type

Easing types are chosen based on how a transition moves in relation to the screen.

##### Begin and end on screen

These transitions use Emphasized easing. It speeds up quickly and then comes to a gentle rest in order to emphasize the end of the transition.

*Illustration: Card expanding in a podcast app.*

This transition begins and ends on screen so it uses Emphasized easing

##### Enter the screen

These transitions use Emphasized decelerate easing. It begins at peak velocity then comes to a gentle rest.

##### Exit the screen permanently

These transitions use Emphasized accelerate easing. It begins at rest and ends at peak velocity. By ending at peak velocity, it gives the impression the exiting component cannot be retrieved.

*Illustration: Card rising from bottom of screen, then retreating quickly back to bottom of screen after being exited.*

This Bottom sheet enters with Emphasized decelerate and exits permanently with Emphasized accelerate

##### Exit the screen temporarily

These transitions use Emphasized easing. By ending at rest just off screen, it gives the impression the exiting component can be retrieved.

*Illustration: Calendar menu is temporarily collapsed to the left.*

This drawer enters and exits temporarily with Emphasized easing

### Duration

Transitions shouldn’t be jarringly fast or so slow that users feel as though they’re waiting. The right combination of duration and easing produces smooth and responsive transitions.

*Illustration: Clock icon is expanded to smoothly take over the screen.*

**Do**

A transition with a well tuned duration is quick and easy to follow

*Illustration: Clock icon is expanded rapidly, in abrupt fashion, to take over the screen.*

**Don’t**

Avoid transitions with such a short duration they become jarring

#### Choosing a duration

Durations are chosen based on these criteria:

##### Transition size

Transitions that cover small areas of the screen have short durations. Those that traverse large areas have long durations. Scaling duration with the size of a transition area gives a consistent sense of speed.

*Illustration: A series of radio buttons are selected on the Settings screen.*

This transition covers a small area with a short 200ms duration

*Illustration: An album is selected that takes over the screen.*

This transition covers a large area with a long 500ms duration

##### Enter vs. exit transitions

Transitions that exit, dismiss, or collapse an element use shorter durations. Exit transitions are faster because they require less attention than the user’s next task.

Transitions that enter or remain persistent on the screen use longer durations. This helps users focus attention on what's new on screen.

*Illustration: Pop up screen on an email draft has option to delete or cancel.*

- An Enter transition has a long duration of 500ms

- An Exit transition has a short duration of 200ms

*Illustration: Bottom sheet uses a longer animation duration to enter and a shorter duration to exit the screen.*

- An Enter transition has a long duration of 500ms

- An Exit transition has a short duration of 200ms
