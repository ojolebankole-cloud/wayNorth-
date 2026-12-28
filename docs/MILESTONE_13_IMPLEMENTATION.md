# WAY/NORTH — Milestone 13: Editorial Composition Engine

Status: implementation package prepared; Flutter runtime validation remains pending in an environment with the Flutter SDK.

## Scope delivered

Milestone 13 adds the editorial composition library, suitability scoring and responsive layout planning, plus a full-bleed artwork renderer. It is designed to be consumed by the immersive weekly status experience in Milestone 14. It does not add the dashboard hero card or alter the existing dashboard/mobile layouts.

## Sixteen composition families

1. Monumental — oversized display typography and compact dramatic hierarchy.
2. Poetic — indented, literary lines and generous leading.
3. Contemporary — modern sans-serif hierarchy and editorial kicker.
4. Swiss Grid — precise grid overlay, index line and measured alignment.
5. Cinematic — centred caption-like verse with atmospheric vignette treatment.
6. Minimal — centred restraint and deliberate negative space.
7. Experimental — offset block, asymmetry and accent marker.
8. Kinetic — angled/staggered typographic band.
9. Typographic Art — oversized letterform echo behind the verse.
10. Literary — warm paper-like reading panel and book typography.
11. Magazine Cover — masthead, headline hierarchy and cover rules.
12. Drop Cap — oversized opening glyph with literary body text.
13. Split Layout — ordered verse segments distributed across two typographic regions.
14. Handwritten Accent — restrained script annotation paired with readable body type.
15. Vertical — vertical editorial rail with a narrow, deliberate reading column.
16. Layered — controlled border and translucent depth layer.

Each definition includes font family/weight, size range, tracking, line height, alignment, preferred region, width/height bounds, decoration grammar, reference placement, colour mode, motion cue and suitability limits.

## Selection and persistence

`DailyScriptureCompositionEngine` scores all 16 families against word count, sentence/punctuation structure, photographic text zones, negative space, brightness, visual density, viewport width, recent composition use and optional preferred family. A small top-scoring pool is used with stable key-based ranking to diversify selections without unstable reshuffling. Assignments are persisted by local day + verse ID. Existing assignments are reused after restart.

## Typography and Scripture integrity

- The engine calculates responsive font size and text width/height bounds.
- It produces line-break insertion offsets without deleting, rewriting or reordering source characters.
- Emphasis is represented as character ranges; it changes styling only, never Scripture wording.
- Split layout divides at a word boundary and keeps the two segments in original reading order.
- Reference placement is part of the composition definition/plan.
- The renderer uses the project's existing bundled font families: Manrope, DMSans, SpaceGrotesk, PlayfairDisplay, Oswald, Caveat and SmoochSans. No external font downloads or new font licensing dependencies were introduced.
- Reduced-motion requests set the plan's motion instruction to `none`.

## Rendering

`ScriptureEditorialArtwork` renders the supplied photograph full-bleed and applies composition-specific layout grammar, contrast treatment, decorative systems, verse, reference and WAY/NORTH edition mark. The widget is a reusable presentation component for Milestone 14; it is not yet connected to a user-facing route in this milestone.

## Files

- `lib/daily_scripture/daily_scripture_composition_engine.dart`
- `lib/daily_scripture/scripture_editorial_artwork.dart`
- `test/daily_scripture_composition_engine_test.dart`
- `docs/MILESTONE_13_IMPLEMENTATION.md`
- `docs/WAYNORTH_DAILY_SCRIPTURE_ARCHITECTURE.md` (extended)

## Validation status

Static source review and archive-level checks can be performed in this package environment. Flutter analyze, Flutter tests, platform builds and screenshot verification require a Flutter SDK/runtime and must not be represented as passed until executed. In particular, the final visual balance of all 16 families should be reviewed at phone, tablet and desktop breakpoints when Milestone 14 integrates the renderer.
