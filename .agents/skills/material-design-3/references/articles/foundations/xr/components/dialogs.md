# XR components — Dialogs

[Official article](https://m3.material.io/foundations/xr/components/dialogs) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

XR guidelines are primarily intended for designers. Find what’s implemented in code in the design kit.

Extended reality (XR) introduces spatial capabilities, such as using depth to make dialogs stand out from the background. Currently, spatial dialogs are only available in   full space  Full space is Android XR’s immersive mode and supports spatial components.   More on full space  . For   home space  Home space is compatible with mobile and large screen apps, but doesn’t support spatial components.   More on home space  , follow Material’s general dialog guidance.

### Color & elevation

XR uses   color roles  Material has 26 standard color roles organized into six groups: primary, secondary, tertiary, error, surface, and outline.   More on color roles   to communicate the elevation of UI elements. Dialogs can use two color options: surface container high or surface container highest.

star

Note:

Color and elevation for spatial dialogs aren’t available in Jetpack Compose yet. These need to be customized manually.

*Illustration: 2 spatially elevated dialogs with surface-container-high and surface-container-highest color roles.*

- Surface container high

- Surface container highest

For effective visual hierarchy, a dialog should be the most prominent element.

Add a scrim behind a dialog to improve its visibility. Scrims prevent other content from being selected until the dialog action is complete.

*Illustration: Dialog with surface-container-highest color and a scrim.*

**Do**

Make sure a spatial dialog’s color is higher than all other UI elements, and use a scrim

The dialog should have the highest elevation in the product.

For example, if the dialog is surface container high, don’t use surface container highest for any other elements.

*Illustration: Dialog with surface-container-high color and no scrim. An orbiter is at a higher elevation than the dialog.*

**Don’t**

If a dialog’s color is surface container high, don’t use surface container highest for any other element

### Usage

Only use basic dialogs in XR. This keeps the required action in the person’s field of view.

*Illustration: Basic dialog in XR.*

**Do**

A basic dialog elevated above an app in home space

*Illustration: Full-screen dialog in XR.*

**Don’t**

Avoid using full-screen dialogs in XR. Required actions could appear beyond a person’s field of view.

### Spatial dialogs

In   full space  Full space is Android XR’s immersive mode and supports spatial components.   More on full space  , dialogs can be   elevated spatially  Spatial elevation displays a component above an app on the Z-axis.   More on spatial elevation   via overrides. This helps dialogs stand out from their background in XR.

*Illustration: Side view of basic dialog showcasing spatial elevation.*

Side view of a basic dialog with spatial elevation in full space

### Behavior

#### Effect

The spatial dialog should scale uniformly. It also fades in when appearing, and fades out when disappearing.

The dialog's scrim only fades in and out.

*Illustration: A direct view of a spatial dialog appearing and disappearing.*

Front view of a spatial dialog in motion in full space

#### Movement

When activated, the spatial dialog rises from the app to the highest resting level on the Z-axis.

When the action is complete, it returns to a normal resting level.

The dialog's scrim stays at the app content level at all times.

To prevent motion sickness, use standard easing and long duration motion tokens.

*Illustration: A spatial dialog elevating on the Z-axis, as seen from a side angle.*

Side view of a spatial dialog in motion in full space

### Placement

Consider factors like field of view, viewing distance, and possible interactions when deciding where to place dialogs in XR.

A dialog’s placement can be adjusted to accommodate specific needs, such as improved ergonomics or right-to-left (RTL) languages.

#### Elevation: Highest resting level

Display spatial dialogs at the highest resting level. When setting the depth value of the highest resting level, make sure the elevated dialog is at a comfortable viewing distance from the person. More on spatial elevation

*Illustration: An animated side view of a dialog moving from the lowest to the highest resting level.*

A spatial dialog moves to the highest resting level in full space

#### Center spatial dialogs in field of view

Spatial dialogs should be centered in a person’s field of view. If the dialog can’t track head movements, position it in the center of the app’s content.

If the dialog can track head movements, configure it with a lazy follow behavior. This keeps the dialog anchored to the center of a person’s field of view until an action is taken.

*Illustration: A dialog follows a person’s head movements, remaining centered in their field of view.*

A dialog in full space stays centered in a person’s field of view

### Accessibility considerations

XR accessibility guidelines are still evolving. Spatial dialogs should follow applicable Material dialog accessibility standards.
