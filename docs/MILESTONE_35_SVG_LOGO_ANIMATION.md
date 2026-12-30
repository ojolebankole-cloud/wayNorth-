# WAY/NORTH — Milestone 35: Logo Animation

## Implemented

- Added `WayNorthAnimatedLogo`, used by the unified Milestone 34 launch surface.
- The launch loads the official `assets/brand/transparent_logo.svg` asset and uses its embedded transparent artwork as the exact visual source.
- Recreated the four existing component regions as clipping masks from the supplied component artwork and reveals them in the agreed order: first component, third component (arrow), second component, fourth component.
- The assembly is choreographed into the first portion of the entrance; the scale-down and upward camera-pullback illusion then run together with a cubic ease-in/out curve.
- After the pullback, the mark has a slow, 2.5 px vertical float. It does not continuously scale or rotate.
- No light sweep, glow, bounce, elastic movement or rotation is added.
- Uses Flutter's `MediaQuery.disableAnimations` preference: reduced-motion users receive the fully assembled, settled mark without entrance or idle motion.
- Removed the obsolete in-app PNG logo and four standalone PNG component assets. The launch now references the official transparent SVG asset only.
- Existing launch card remains in the same parent launch surface while the logo animation runs.

## Source asset finding / limitation

The supplied file named `transparent_logo.svg` is not a path-based vector SVG. Its root SVG contains a single `<image>` element whose `href` is a base64-embedded 1536 × 1536 PNG. It has no vector `<path>` elements or independently addressable vector components. To preserve the exact supplied appearance without redrawing or distorting the mark, the implementation decodes the transparent image embedded inside that SVG and reveals the four established regions with clipping masks. The four component shapes are therefore animated as masked regions of the official embedded artwork, not as separate SVG vector paths.

For true resolution-independent vector rendering and native per-component SVG animation, the brand source must be supplied as a genuine vector SVG containing the four separate component paths (or equivalent groups). No new logo geometry has been invented here.

## Verification status

- Source-level inspection completed.
- Confirmed the launch widget no longer references the former `waynorth_logo.png` or the old component PNG files.
- Updated the Milestone 34 widget tests to disable animations during deterministic test runs.
- Flutter/Dart SDK is not available in this environment; `flutter analyze`, widget tests and Android/iOS/web builds have not been executed. Run CI before treating this milestone as runtime-verified.
