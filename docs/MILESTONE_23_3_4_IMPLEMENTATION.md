# WAY/NORTH — Milestone 23.3–23.4 Implementation

## 23.3 Consistent Glass Design System

- Introduced `_NorthGlassTokens` as the single source for desktop glass blur strengths, tint limits, edge/highlight opacity, radii, refraction colour and elevation.
- Standardized `_NorthGlass` surfaces around the same clipped, layered material: backdrop blur, translucent warm-neutral tint, fine white edge, upper specular highlight and restrained depth.
- Kept two deliberate optical strengths within the same system: a stronger floating navigation treatment and a quieter content-surface treatment for the Biblical Companion.
- Unified the companion love control, selected-state badge and small companion controls with the same token palette and shared backdrop treatment.
- Preserved clear content hierarchy: cards remain readable and do not become opaque white panels or compete with the navigation layer.

## 23.4 Performance and Compatibility

- Added one `BackdropGroup` around the desktop dashboard layer stack.
- Converted desktop glass surfaces to `BackdropFilter.grouped`, allowing equivalent blur filters to share backdrop capture where supported by Flutter.
- Standardized the main content blur at 18 sigma and navigation blur at 22 sigma; small companion controls use 12 sigma.
- Kept blur regions clipped to their rounded or dome-shaped bounds.
- Added a high-contrast path that disables backdrop blur and increases surface opacity for legibility.
- Left the native mobile dashboard and mobile navigation outside the desktop `BackdropGroup`; mobile visual components were not restyled.
- Added regression assertions that the desktop dashboard has one scoped backdrop group and the mobile dashboard does not.

## Design rationale

Apple's Liquid Glass guidance recommends reserving the strongest floating glass treatment for functional controls and navigation, while keeping content-layer surfaces quieter to preserve hierarchy. WAY/NORTH applies that distinction: the dock is the prominent floating glass layer; Biblical Companion cards use coordinated frosted content surfaces from the same visual system. This is a custom Flutter implementation, not Apple's native Liquid Glass API.

## Verification status

- Source and test changes: implemented.
- Whitespace/conflict-marker scan: passed; no trailing whitespace or conflict markers found.
- Flutter test execution: not run in this environment (no Flutter SDK available).
- Git push / GitHub Actions: intentionally not performed, per project rules.
