# WAY/NORTH Windows Desktop Visual Specification

## Reference interpretation
The target is the application canvas inside the photographed landscape tablet. The tablet bezel, hands, and black photograph margins are not application UI. The desktop implementation uses the reference's visual grammar while retaining WAY/NORTH's Bible-journey content.

## Composition
- Desktop/Windows landscape only for this redesign; the existing mobile experience is retained separately.
- Warm off-white canvas, compact brand/search/action toolbar, and balanced two-column workspace.
- Left column: page heading, large primary information surface, and two smaller lower surfaces (light library surface and dark recent-discovery surface).
- Right column: profile heading, independently positioned transparent character portrait, floating metadata pills, overlapping glass information layer, compact metrics, and a dark floating status chip.

## Surface language
- Light translucent panels with blur, fine white borders, restrained shadows, and rounded corners.
- A contrasting dark lower information panel.
- Floating pills and controls should sit above the canvas rather than be boxed into one large profile card.

## Waveform language
- Repeating circular dots in a dense horizontal matrix, coral/red tint, regular horizontal and vertical spacing, variable column heights, and a subtle baseline.
- Do not replace the dot matrix with a conventional line chart or bar equalizer.

## Portrait
- Use the existing transparent WebP character assets.
- Position the portrait independently on the right side; do not place it inside a white card or avatar circle.
- Glass information layers intentionally overlap the lower portrait region.

## Navigation
- Raised translucent dome/semicircular platform at bottom centre.
- Five circular controls follow an arc; inactive controls are light, selected centre control is dark.
- Horizontal drag/swipe changes the selected destination and cycles the icon positions around the arc; tap selects a destination.

## Acceptance checks
1. Compare overall landscape proportions and two-column balance.
2. Check portrait cutout, scale, placement, and overlap.
3. Check glass blur, transparency, border and shadow restraint.
4. Check waveform dot density, spacing, varying heights, and baseline.
5. Check dark/light surface contrast and aligned metrics.
6. Check curved dock geometry, centre selection, tap, swipe, and transition.
7. Verify on a Windows desktop at common landscape resolutions; compilation alone is not visual sign-off.

## Known reference limitation
The supplied reference is a low-resolution perspective photograph, not an original design file. Exact pixel coordinates, font files, and blur parameters cannot be measured reliably. The implementation therefore follows the visible proportions and spatial relationships and requires screenshot-based calibration on Windows.
