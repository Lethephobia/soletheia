# Shape — Corner radius scale

[Official article](https://m3.material.io/styles/shape/corner-radius-scale) · [Topic index](../../../styles.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

Material components use a corner radius scale to define all rectangular shapes, such as buttons, carousels, and dialogs.

*Illustration: Illustration of range of shapes.*

M3 defines corner radii using a shape scale. This can be used to create both uniform and asymmetrical shapes.

### Shape tokens

Material has shape corner tokens to define all corners, and corner-value tokens for individual corners. Learn more about design tokens

Close

#### Corner radius scale

The Material 3 shape system uses a size-based scale with ten styles. Styles are assigned to components based on the desired amount of roundedness.

- None - 0dp

- Extra small - 4dp

- Small - 8dp

- Medium - 12dp

- Large - 16dp

- Large increased - 20dp

- Extra large - 28dp

- Extra large increased - 32dp

- Extra extra large - 48dp

- Full - fully rounded corners

Apply shape styles using tokens

*Illustration: 10 corner radii styles.*

Steps on the scale are named for the amount of roundedness applied to the corner

*Illustration: Components illustrating the old 3-level shape scale.*

M2: Three-level shape scale based on the size of the component container

*Illustration: Components illustrating the new 10-level shape scale.*

M3: Ten-level shape scale based on the roundedness of shape corners

### Symmetry

Components can have either symmetric or asymmetric corner shapes. Symmetric shapes have the same values for all corners, while asymmetric shapes can have corners with different values.

Both symmetric and asymmetric shapes use the same 10-step scale.

Asymmetrical shapes are used in M3 components with closely-grouped items, such as menus and split buttons. These are called inner corners.

*Illustration: 3 shapes illustrating symmetrical and asymmetrical styles.*

Inner corner component tokens always map to individual corner shape tokens

### Customizing shapes

Generally, products should consistently use the Material 3 shape styles. However, customization is sometimes necessary, and even encouraged, for hero moments or custom components. Shapes can be customized at the style or component level.

#### Style changes

The corner radius shape style, like medium, can be customized to be a different size.

This applies the change to all components mapped to that shape style, unless they have an override.

*Illustration: Shapes with different corner radii.*

Customizing the corner size of the medium style applies the change to all components using this style, such as cards and small FABs

#### Component changes

The style of a specific component, such as a button, can be changed by customizing which corner radius shape style it maps to.

For example, by default, buttons are mapped to the full corner radius shape style. If your product needs a less rounded shape, remap the token to another style in the shape scale, such as small or medium.

*Illustration: Components with different corner radii.*

Remapping the shape for a component to a different style applies the change to just that component across the UI

The shape style family can be customized from rounded to cut. This makes the corner a straight line instead of curved.

Add extra padding to avoid cutting off content in information-dense components.

For example, a large cut corner on a card will clip content and images in the area more than a rounded corner of the same size.

*Illustration: Card with text and full corners.*

**Caution**

Be careful not to apply large or full corners to information-dense components, such as cards

*Illustration: Carousel with images with rounded corners.*

**Do**

Shapes can be intentionally rounder to add more visual variety

*Illustration: Carousel with full rounded shapes.*

**Do**

Add unexpected moments by switching between square and fully rounded shapes

#### Adjust for optical roundness

When nesting rounded objects, avoid using the same corner radii for both objects. This can make the corners look unbalanced.

Instead, adjust the corner radii to be proportional to each other; this is called optical roundness. To calculate optical roundness:

- Outer radius - padding = inner radius

- For example: 48dp - 14dp = 34dp

*Illustration: 3 parts of corner radii to adjust.*

- Padding

- Outer radius

- Inner radius

*Illustration: Nested carousel with optical roundness.*

**Do**

Use different corner radii values for nested components so they have optical roundness

*Illustration: Nested radii with the same roundness as its container.*

**Don’t**

Avoid using the same corner radius value for nested objects

#### Using the shape library

The Material 3 shape library can be used to create more interesting containers. Use the shape library for mostly visual elements. Avoid applying unconventional shapes to text-heavy containers.

Shapes should be used sparingly to provide a stronger emphasis and moments of delight.

*Illustration: Unexpected shapes in carousel.*

Leverage the Material shape library for moments of delight
