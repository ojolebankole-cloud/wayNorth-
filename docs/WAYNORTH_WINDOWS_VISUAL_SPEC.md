# WAY/NORTH Windows Desktop Visual Specification

## Reference interpretation
The target is the application canvas inside the photographed landscape tablet. The tablet bezel, hands, and black photograph margins are not application UI. The desktop implementation uses the reference's visual grammar while retaining WAY/NORTH's Bible-journey content.

## Composition
- Desktop/Windows landscape only for this redesign; the existing mobile experience is retained separately.
- Warm off-white canvas, compact brand/search/action toolbar, and balanced two-column workspace.
- Left column: page heading, large primary information surface, and two smaller lower surfaces (light library surface and dark recent-discovery surface).
- Right column: profile heading, independently positioned transparent character portrait, floating metadata pills, overlapping glass information layer, compact metrics, and a dark floating status chip.

## Surface language
- A warm, softly graded off-white canvas with no enclosing card around the greeting/weather strip.
- Solid light surfaces for primary study and Recent Discovery; use a fine border and restrained shadow rather than applying blur indiscriminately.
- Translucent floating surfaces only where the composition calls for depth (navigation dome, compact metadata pills, and selected companion overlays).
- The Creation at a Glance card is a coral accent surface with a visible globe; it is not a dark panel.
- Dark surfaces are reserved for selected controls and small status accents, not used as the default treatment for every supporting card.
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

## Milestone 1 — desktop composition implementation
- The desktop workspace uses a 56:44 left/right split at landscape widths, matching the reference's visual balance. The left side owns the journey heading, primary study surface, and supporting cards; the right side owns the companion portrait composition and its related surfaces.
- The primary workspace height now responds to the available desktop viewport rather than always reserving a fixed 610 px. This reduces unnecessary vertical scrolling on shorter Windows windows while retaining a capped composition on taller screens.
- At narrower desktop widths (below 1120 px), the two territories stack in a deliberate, readable order instead of compressing the portrait and lower cards into unusable columns.
- The scroll area reserves space beneath its content for the floating navigation deck, reducing the chance that the dock obscures the final dashboard content.
- The existing welcome/weather strip, card treatments, waveform geometry, and individual component styling are intentionally unchanged in this milestone; they belong to later roadmap milestones.
- The supplied visual reference is preserved at `docs/reference/waynorth_dashboard_visual_reference.webp` for repeated side-by-side inspection during subsequent milestones.


## Milestone 2 — Canvas-level greeting and live context

The desktop greeting, date, automatic location, weather, humidity, refresh action, and local clock are presented directly on the pale application canvas. The former enclosing white rounded card, border, and shadow have been removed. The content uses an editorial greeting group and a compact responsive context row; at narrower desktop widths the groups wrap beneath one another without introducing a surface. Open-Meteo and OpenStreetMap attribution remains visible as small canvas-level links. The clock identifies the device's local timezone abbreviation alongside the local-time label. Mobile layout is unchanged.


## Milestone 3 — Primary Scripture-study surface
- The primary study surface follows the reference's compact title/action row, concise information row, dominant right-aligned numerical objective, broad lower visualization area, and integrated bottom action.
- Current passage, reading time, reading status, the 20-minute objective, progress, elapsed minutes, and Continue Reading remain present.
- The objective percentage is the dominant numerical element; the progress bar is visually quieter and the waveform receives the flexible lower area.
- The existing dot-wave painter is intentionally unchanged in this milestone. Dot count, distribution, peak geometry, baseline, and animation calibration are Milestone 4.

## Milestone 4 — Reference dot-matrix waveform system

The desktop dashboard uses a shared custom `NorthDotWavePainter` for the main
Scripture-study waveform and the two stacked Life & Legacy companion strips.
The painter uses a dense responsive dot grid, a persistent lower band, an
irregular multi-peak envelope, fine coral circles, a subtle baseline, and very
low-amplitude phase motion driven by the existing ambient animation. The two
companion strips use distinct profile variants and scale so they read as a
paired secondary visualization rather than duplicate copies. The separate
Lottie accent in Recent Discovery remains a different decorative element.


## Recent Discovery supporting card — Milestone 5

- Recent Discovery is a light surface, not a dark panel. Use a warm-white
  near-white gradient, a fine warm-grey border and a restrained low-elevation
  shadow so it belongs with the reference's bright supporting surfaces.
- Keep the discovery label, current passage, daily-rhythm percentage and
  tap-to-open interaction. Use ink typography and a small coral identity mark.
- The existing `wave_accent.json` Lottie remains the card's expressive accent,
  but is enlarged to a 118×90px responsive visual region and anchored to the
  lower-right. Its visual footprint must
  remain behind/away from the left-aligned title, passage and percentage; it
  must not cover text or become a competing focal point.
- Keep the animation clipped to the rounded card and ignore pointer input so
  the complete card remains an easy, predictable tap target.


## Milestone 6 — Creation at a Glance accent-globe composition
- Replace the former charcoal/black card with a warm WAY/NORTH coral gradient (peach-coral through deeper coral-red). The accent colour is the dominant surface identity.
- Preserve the Earth globe as the card's visual background, positioned on the right with a gentle ambient drift and tap response. A new transparent cut-out derivative removes the source image's black photographic field so the card gradient remains visible around the globe; the original `earth_globe_reference.png` remains unchanged as the provenance/source asset.
- Use a soft radial highlight and a localized warm darkening gradient behind the left-side copy only. Do not put a full-card dark overlay over the globe.
- Keep the heading, description, Explore action, and continent/ocean tags in the foreground with high-contrast white typography and translucent light controls.
- Retain both globe tap and Explore actions. Verify the globe remains legible at the actual compact supporting-card aspect ratio and that the left copy remains readable without covering the primary globe detail.


## Milestone 7 — Biblical Companion profile composition
- Treat the companion as a portrait-led profile composition, not a portrait with unrelated floating cards. The character name and role form a clear editorial identity block at the upper-left; heart and overflow actions remain in the upper-right.
- Keep the transparent character asset independently positioned on the right as the dominant visual anchor. Preserve the original portrait pixels and alpha channel; do not put it inside a circular avatar, opaque card, or white frame.
- Reserve a narrow metadata lane below the identity block for age/lifespan context, testament, and companion designation. Keep this lane left of the face so labels do not cross important facial features.
- Place the Scripture Profile chip over the lower garment area, paired with a compact Life & Legacy surface and the two distinct dot-matrix strips. These surfaces should feel spatially connected to the portrait without obscuring the face.
- Let the Story Worth Knowing panel overlap the lower portrait/body region, then align the Portraits and Scripture metrics as a balanced bottom row. The Growing in the Word chip floats above the story panel rather than covering its copy.
- Preserve character selection, love interaction, Explore action, catalogue counts, testament and age metadata. Never invent age or biographical details when Scripture does not record them.


## Milestone 8 — Companion metrics and paired secondary waveforms
The desktop Biblical Companion now uses a compact name/role header and factual age/testament metadata, followed by two coordinated dotted information surfaces: Life & Legacy and Scripture Thread. These waveforms are illustrative motifs rather than measured values. The bottom metrics are explicitly global catalogue/canon facts (portrait records and Bible book count), not character-specific scores. The Story Worth Knowing panel remains actionable, and the floating indicator describes selection state only. Do not add invented lifespan, spiritual-growth, legacy, or biblical-appearance metrics.


## Milestone 9 — Floating curved navigation dome
- Desktop navigation is a single floating 430 × 116 px glass platform with a broad, shallow arched crown and a subtly curved lower rim. The supplied reference's five controls sit on an arc rather than a straight row.
- Use a clipped backdrop blur and translucent warm-white layered surface, a fine perimeter highlight, soft cast shadow and restrained lower-rim definition. The platform must remain visibly separate from the canvas without becoming an opaque card.
- Keep five circular controls in their established destination order. The selected destination is always brought to the centre of the arc, enlarged and rendered near-black with a soft elevation halo; inactive controls remain light.
- Hover and press feedback are short and restrained. Tooltips and semantic labels expose every destination; horizontal swipe navigation remains supported.
- Reserve 146 px of desktop scroll-bottom clearance so the floating platform does not conceal the last dashboard content. Mobile navigation is intentionally unchanged.
- The added widget test checks the platform and the five destination tooltips. Confirm actual Windows rendering and interaction by screenshot/runtime testing before visual sign-off.


## Milestone 10 — Final refinement and verification record
- Keep the desktop canvas softly warm and atmospheric without introducing a card behind the greeting/weather information.
- Maintain a clear material hierarchy: solid light study/discovery surfaces, coral globe feature surface, transparent portrait composition, selective translucent companion overlays, and a floating translucent navigation dome.
- Glass panels use a slightly softer white tint, a finer border and a more restrained shadow. Do not apply backdrop blur to every card.
- Preserve the independent desktop/mobile compositions. The desktop layout is exercised at 1024×768, 1280×720, 1366×768, 1600×900 and 1920×1080 in widget regression coverage; the existing 430×932 mobile test remains in place.
- A source-level defect in the Milestone 8 companion waveform key and its corresponding widget assertion (literal escaped newline characters in Dart source) was corrected during the final audit.
- Runtime acceptance still requires Flutter/Dart execution, Windows desktop and desktop-web launches, actual screenshots at representative sizes, and interaction checks with location permission/network access. Do not equate added widget tests with executed tests or screenshot verification.
