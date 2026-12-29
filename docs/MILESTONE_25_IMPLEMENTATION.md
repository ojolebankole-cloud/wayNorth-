# WAY/NORTH — Milestone 25 Implementation

## Scope

Milestone 25 updates the two existing dashboard Lottie assets, improves the
Recent Discovery desktop card's responsive composition, and explicitly keeps
browser zoom available for Flutter web on desktop, tablet, and mobile.

## 25.1 — Accent-aware Lottie animations

- Added `_accentLottieAsset`, a shared Lottie construction helper.
- The helper applies a runtime `ValueDelegate.color` to the animation's vector
  `Fill 1` nodes using the active `ThemeData.colorScheme.primary`.
- The current theme primary is explicitly aligned with WAY/NORTH's existing
  Champagne Rose Gold accent (`champagneRoseGold`).
- `wave_accent.json` (Recent Discovery) and `church_accent.json` (brand mark in
  the application header) now use the same runtime accent treatment.
- The animation JSON files remain unchanged; recolouring is performed at
  render time and follows future theme-primary changes after rebuild.

## 25.2 — Recent Discovery animation sizing

- Increased the desktop card's share of the lower dashboard row to provide
  enough room for the illustration without compressing the neighbouring
  library card excessively.
- The animation width and height are calculated from the card's constraints.
- Its positioned bounds remain inside the card's clipped stack; no negative
  positioning is used.
- Passage and supporting text widths are calculated alongside the animation
  width so the illustration and copy retain a dedicated visual zone.
- The existing card shape, light gradient, typography, content and interaction
  are retained.

## 25.3 — Flutter web zoom

- Added a project-owned `web/index.html` so the web viewport configuration is
  explicit and survives as a tracked project asset.
- The viewport permits scaling up to 500% and explicitly keeps user scaling
  enabled (`user-scalable=yes`).
- Desktop users retain browser zoom shortcuts and browser menu zoom controls.
  Tablet and mobile users retain browser pinch-to-zoom.
- No JavaScript gesture interception or custom zoom controls were added.

## 25.4 — Visual consistency review

- Both Lottie assets now share one accent source and one runtime delegate path.
- Recent Discovery's animation is clipped to its own card and sized from the
  card's actual constraints.
- The desktop-only Recent Discovery card and its row allocation are the only
  dashboard composition elements changed in this milestone.
- No Liquid Glass implementation, companion composition, dashboard header
  scrolling, Scripture flow, or navigation destinations were changed.

## 25.5 — Regression coverage

- Extended the Recent Discovery widget test to assert the Lottie bounds remain
  inside the card and that the header Lottie is present.
- Added a web viewport test for the 500% zoom ceiling and enabled user scaling.
- Existing mobile dashboard, navigation, scripture, companion and desktop
  regression tests are retained.

## Verification status

Static source and asset checks are available in the accompanying handoff. The
Flutter test suite and platform builds have not been run in this environment
because Flutter/Dart SDKs are unavailable here. GitHub Actions has not been
triggered and no Git push has been made.
