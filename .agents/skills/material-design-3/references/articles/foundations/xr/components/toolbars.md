# XR components — Toolbars

[Official article](https://m3.material.io/foundations/xr/components/toolbars) · [Topic index](../../../../foundations.md)

Material Design by Google, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted from the rendered article to Markdown on 2026-11-27.

star

Note:

XR guidelines are primarily intended for designers. Find what’s implemented in code in the design kit.

Extended reality (XR) interfaces have special design requirements, like showing apps in 3D space. Material has an XR toolbar with custom specs and guidance. Read XR developer documentation for more details.

### Variants

There is one toolbar   orbiter  Orbiters are floating elements that control the content within spatial panels.   More on orbiters  . It closely aligns with the   floating toolbar  Floating toolbars float on top of page content and can provide contextual, dynamic actions.   More on toolbars  . It can be configured to be horizontal or vertical. Go to XR toolbar API reference

*Illustration: Horizontal and vertical toolbar orbiters.*

- Horizontal floating toolbar

- Vertical floating toolbar

### Anatomy

*Illustration: 2 elements of a toolbar orbiter: container and placed components.*

- Container

- Placed components

### Color & elevation

XR uses color to communicate the elevation of UI elements and orbiters. With spatial elevation, the toolbar displays above the   spatial panel  In Android XR, a spatial panel is a container for UI elements, interactive components, and immersive content.   More on spatial panels   on the Z-axis. Elevated toolbars can use any of these color options:

*Illustration: 4 versions of toolbar elevation color strategy.*

- Surface container

- Surface container high

- Surface container highest

- Tertiary container

### Measurements

*Illustration: Diagram with measurements for toolbar orbiters.*

Measurements for toolbar orbiters

*Illustration: Diagram with 12dp padding for toolbar orbiters.*

Padding for toolbar orbiters

### Usage

A toolbar can appear in an   orbiter  Orbiters are floating elements that control the content within spatial panels.   More on orbiters   for a more immersive experience. Currently, this spatial capability is only available in   full space  Full space is Android XR’s immersive mode and supports spatial components.   More on full space  . In   home space  Home space is compatible with mobile and large screen apps, but doesn’t support spatial components.   More on home space  , use a regular toolbar on the same plane as the body content to mimic a 2D experience.

*Illustration: Animation showing a toolbar changing from 2D to 3D.*

A toolbar’s behavior and placement changes from a 2D to a 3D experience

### Behavior

#### Local context (recommended)

When placed in local context, the toolbar orbiter is centered at the bottom of the spatial panel it controls.

It repositions in response to layout or content changes.

*Illustration: A toolbar orbiter placed in local context.*

In most cases, toolbars should be placed in local context. The orbiter is centered and anchored to the bottom of the panel it controls.

#### Global context

When placed in global context, the toolbar orbiter is centered at the bottom of the app.

It stays anchored to the app during layout or content changes.

*Illustration: A toolbar orbiter placed in global context.*

**Caution**

In global context, toolbar orbiters are centered and anchored to the bottom of the app. This use case is less common, as toolbars usually contain actions that control a specific panel.

#### Expand & collapse

Toolbar orbiters with more than five items can expand and collapse to reveal or hide additional content.

When a toolbar orbiter expands, it stays within the bounds of the adjacent spatial panel.

Alternatively, more complex toolbars can be split into multiple toolbars.

*Illustration: A spatial panel with a Google document has a toolbar orbiter that expands from 5 to 10 items.*

Toolbar orbiters can expand to reveal additional content, but should stay within the bounds of the adjacent spatial panel

#### Additional toolbars

In some cases, full space apps can have more than one toolbar orbiter, placed in either global or local context.

*Illustration: An app switches between 1 and 2 toolbar orbiters.*

**Caution**

Limit the use of multiple toolbars to rare cases when additional spatialization improves usability

### Placement

#### Offset & inset positioning

In full space, a toolbar orbiter can be positioned adjacent to or overlap a spatial panel.

*Illustration: Toolbar orbiter with offset positioning.*

**Do**

The recommended toolbar orbiter position from the spatial panel is:

- Offset by 20dp or

- Inset by 12dp

*Illustration: Toolbar orbiter with inset positioning above 12dp that obstructs content on the spatial panel.*

**Don’t**

To prevent content obstruction, don’t overlap the toolbar orbiter and spatial panel above 12dp

#### Horizontal alignment

*Illustration: A horizontal toolbar orbiter placed within the bounds of its spatial panel.*

**Do**

Always align the toolbar orbiter within the horizontal bounds of nearby spatial panels

*Illustration: A horizontal toolbar orbiter that extends beyond the width of its spatial panel.*

**Don’t**

The toolbar orbiter shouldn’t exceed the width of adjacent spatial panels

#### Vertical alignment

*Illustration: A vertical toolbar orbiter placed within the bounds of its spatial panel.*

**Do**

Always align the toolbar orbiter within the vertical bounds of nearby spatial panels

*Illustration: A vertical toolbar orbiter that extends beyond the height of its spatial panel.*

**Don’t**

The toolbar orbiter shouldn’t exceed the height of adjacent spatial panels

#### Spatial panel alignment

By default, toolbar orbiters are center-aligned to the spatial panel. Their placement can be adjusted to accommodate specific user needs, such as improved ergonomics or right-to-left (RTL) languages.

*Illustration: Toolbar orbiter alignment options in relation to spatial panels.*

Depending on the configuration (horizontal or vertical) of the toolbar orbiter, it can align to the center, left, right, top, or bottom of a spatial panel

Avoid placing a vertical toolbar orbiter between spatial panels.

This negatively affects the interface structure and can make it difficult to find.

*Illustration: A vertical toolbar orbiter is placed between 2 spatial panels.*

**Don’t**

Don't place a vertical toolbar orbiter between spatial panels

### Accessibility considerations

XR accessibility guidelines are still evolving. XR toolbars should follow applicable Material toolbar accessibility standards.
