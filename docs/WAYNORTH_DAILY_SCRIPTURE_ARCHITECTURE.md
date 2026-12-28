# WAY/NORTH Daily Scripture Editions — Architecture

Milestones 11–15 build the feature incrementally.

1. Scripture Engine: verified verse catalogue, hybrid selection, weekly assignment, local persistence, availability rules and archive.
2. Photography Engine: image metadata, crop/negative-space suitability, non-repeating assignments.
3. Editorial Composition Engine: extensible layout families, verse-aware typography and image-aware placement.
4. Weekly Status Experience: full-screen progression, segmented status, locked future days and motion.
5. Dashboard integration and cross-platform verification.

## Invariants
- The local week begins Sunday and ends Saturday.
- A day is available only when its local date is today or earlier within the current week.
- All seven assignments are generated once and persisted; future entries remain hidden until their date.
- Verse text and reference are content, never rewritten by typography/layout.
- Verse, background, composition and date assignments must remain stable once published for a day.
- Theme variety is a selection preference, not a theological classification or claim about a passage.
- The starter catalogue is curated and finite; expand it with source-verified KJV entries rather than inventing quotations.


## Milestone 12 photography catalogue
The Photography Engine now loads a 59-image WebP catalogue. See `docs/MILESTONE_12_COMPLETE.md` for its metadata schema, assignment stability and validation boundary.

## Milestone 13 — Editorial Composition Engine

The editorial layer is implemented in `daily_scripture_composition_engine.dart` and `scripture_editorial_artwork.dart`. Its 16 named composition families are distinct spatial and decorative systems. Selection considers verse length and structure, photographic text-safe zones and negative space, brightness, visual density, viewport size and recent use. A day/verse assignment is persisted to SharedPreferences. The plan supplies responsive type sizing, layout region, alignment, line-break offsets, emphasis ranges, reference placement, contrast/scrim hints and motion instruction. `ScriptureEditorialArtwork` is the reusable full-bleed renderer for the next immersive-status milestone. Source Scripture text is never rewritten; line breaks are inserted only at word boundaries and emphasis changes style only.


## Milestone 14 — Immersive Weekly Status
- `DailyScriptureStatusScreen` orchestrates the weekly Scripture, photography, and editorial composition engines.
- The current date is selected on entry; future entries are gated by `DailyScriptureEntry.isAvailable`.
- Viewing an available current-week edition persists its viewed state.
- The status view supports weekday segment selection, tap-side navigation, horizontal swipes, and a previous-week archive picker.
- Archived editions are read-only and preserve their verse/photo/composition assignments.
- Reduced-motion preferences suppress ambient image scaling and use immediate/quiet transitions.
- The dashboard hero-card launch/expansion treatment is scheduled for Milestone 15.


## Milestone 15 — Dashboard Integration
- The desktop-only `DailyScriptureHero` is appended after the existing Living Insights strip, making it the final home-screen content element without redesigning or replacing existing dashboard sections.
- The mobile dashboard branch is unchanged, in accordance with the original project handover constraint.
- Hero and status screens independently load the same persisted Scripture, photograph, and composition assignments. Responsive plans can recalculate typography geometry while retaining the assigned editorial family.
- Daily Scripture text, photo metadata, composition library, fonts, and all 59 WebP backgrounds are bundled for offline rendering.
- See `docs/MILESTONE_15_IMPLEMENTATION.md` for files, verification boundaries, and release checks.
