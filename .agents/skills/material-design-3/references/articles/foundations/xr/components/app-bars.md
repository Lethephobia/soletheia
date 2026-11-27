# XR components — App bars

[Official article](https://m3.material.io/foundations/xr/components/app-bars) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

XR guidelines are primarily intended for designers. Find what’s implemented in code in the design kit.

Extended reality (XR) interfaces have special design requirements, like showing apps in 3D space. Material has an XR app bar with custom specs and guidance. See XR developer documentation for more details.

### Variants & configurations

There is one app bar   orbiter  Orbiters are floating elements that control the content within spatial panels.   More on orbiters  . It closely aligns with the   small app bar  Small app bars display information and actions in compact layouts. They're often used for scrolled views on subpages that require back navigation and multiple actions.   More on small app bars  . It can be configured to be center-aligned or left-aligned.

*Illustration: Center and left-aligned app bar orbiters.*

- Center-aligned app bar

- Left-aligned app bar

### Anatomy

*Illustration: Diagrams of app bar orbiters identifying 4 internal elements.*

- Container

- Headline

- Trailing icons

- Leading icon

### Color & elevation

XR uses color to communicate the elevation of UI elements and orbiters. With spatial elevation, the app bar displays above the   spatial panel  In Android XR, a spatial panel is a container for UI elements, interactive components, and immersive content.   More on spatial panels   on the Z-axis. Elevated app bars can use any of these color options:

*Illustration: 3 versions of app bar elevation color strategy.*

- Surface container

- Surface container high

- Surface container highest

### Measurements

*Illustration: Diagrams with measurements and padding for app bar orbiters.*

Measurements and padding for app bar orbiters

### Usage

An app bar can appear in an   orbiter  Orbiters are floating elements that control the content within spatial panels.   More on orbiters   for a more immersive experience. Currently, this spatial capability is only available in   full space  Full space is Android XR’s immersive mode and supports spatial components.   More on full space  . In   home space  Home space is compatible with mobile and large screen apps, but doesn’t support spatial components.   More on home space  , use a regular app bar on the same plane as the body content to mimic a 2D experience.

*Illustration: Animation showing an app bar changing from 2D to 3D.*

An app bar’s behavior and placement changes from a 2D to a 3D experience

### Behavior

#### Global context

When placed in global context, the orbiter is centered at the top of the app it controls.

It stays anchored to the app during layout or content changes.

This ensures navigation elements are always easy to find and use.

*Illustration: An app bar orbiter placed in global context.*

Global app bar orbiters should be centered and anchored to the top of the app

#### Local context

When placed in local context, the orbiter is centered at the top of the spatial panel it controls.

It repositions in response to layout or content changes.

*Illustration: An app bar orbiter placed in local context.*

**Caution**

Local app bar orbiters should be centered and anchored to the top of the panel. However, this is less common, so make sure that it contains actions that only affect its anchored panel.

#### Additional app bars

In most cases, apps should only have one app bar orbiter, placed in global context.

*Illustration: An app switches between 1 and 2 app bar orbiters.*

**Caution**

Limit the use of multiple app bars to rare cases when additional spatialization improves usability

### Placement

#### Offset & inset positioning

In full space, an app bar orbiter can be positioned:

- Offset 20dp from the spatial panel

- Inset 12dp, overlapping spatial panel without obstructing content

*Illustration: App bar orbiter with offset positioning.*

**Do**

An app bar orbiter with a 20dp offset creates visual separation from the spatial panel

*Illustration: App bar orbiter with inset positioning that obstructs content..*

**Don’t**

Don’t overlap the app bar orbiter and spatial panel more than 12dp

#### Horizontal alignment

*Illustration: An app bar orbiter placed within the bounds of its spatial panel.*

**Do**

Always align the app bar orbiter within the bounds of nearby spatial panels

*Illustration: An app bar orbiter that extends beyond the width of its spatial panel.*

**Don’t**

The app bar orbiter shouldn’t exceed the width of adjacent spatial panels

#### Spatial panel alignment

By default, app bar orbiters are center-aligned to the spatial panel. Their width and placement can be adjusted to accommodate specific user needs, such as improved ergonomics or right-to-left (RTL) languages.

*Illustration: App bar orbiter alignment options in relation to spatial panels: left, center, and right-aligned.*

App bar orbiters can align to the center, left, or right of the spatial panel

#### Width boundaries

An app bar orbiter’s width should adjust to stay in a person’s field of view.

This makes crucial navigation elements easy to find.

*Illustration: An app bar orbiter with a width that fits in a person’s field of view.*

**Do**

Adjust the width of the app bar orbiter to fit in a person’s field of view

It’s not recommended to increase the width of an app bar orbiter beyond a person’s natural field of view.

This creates a visual imbalance and makes it difficult to find navigation elements.

*Illustration: An app bar orbiter that exceeds the panel’s width and a person’s field of view.*

**Don’t**

Avoid expanding the app bar orbiter beyond the adjacent panel’s width and a person’s field of view

#### Adaptable width

When placed in a local context, an app bar orbiter can expand to the width of its adjacent spatial panel.

Be sure the orbiter stays in a person’s field of view, and test for usability.

*Illustration: 2 app bar orbiters with the same width as their adjacent spatial panels.*

**Caution**

Use caution before expanding the app bar’s width to match its spatial panel. The orbiter may not fit in a person’s primary field of view.

### Accessibility considerations

XR accessibility guidelines are still evolving. XR app bars should follow applicable Material app bar accessibility standards.
