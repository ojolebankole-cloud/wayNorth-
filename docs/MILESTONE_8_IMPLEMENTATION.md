# Milestone 8 — Secondary Waveforms & Companion Metrics

## Scope
Reorganised the desktop Biblical Companion's right-column information hierarchy while preserving the character picker, transparent portrait, favourite control, Explore action, and separate mobile composition.

## Implementation
- Kept the character name and role as the compact identity header, with lifespan and testament metadata in a concise secondary lane.
- Replaced the former single paired-wave card with two coordinated, equal-weight information surfaces:
  - **Life & Legacy** — a dot-matrix narrative motif with a factual catalogue note/reference where one exists.
  - **Scripture Thread** — a second dot-matrix motif contextualised by the character's testament and available catalogue reference.
- Retained the irregular, dense coral dot-matrix renderer and gave each surface a distinct phase/profile so the two visualisations read as a coordinated pair rather than duplicates.
- Repositioned the Story Worth Knowing panel below the waveforms and retained its Explore interaction.
- Replaced the previous broad bottom metric cards with compact, icon-led facts:
  - portrait records in the bundled character catalogue;
  - the 66 books of the Bible.
- Replaced the prior “Growing in the Word” status wording with a restrained “Companion selected” indicator. It is a UI state label, not a measurement of spiritual growth.

## Data integrity
No lifespan, legacy score, spiritual-growth score, number of biblical appearances, or Scripture count has been fabricated. Lifespan is only shown from the existing character catalogue. A catalogue reference is shown only when present. The two waveforms are illustrative visual motifs, not plotted data or measurements. The portrait-record count is the loaded catalogue record count (55 in the bundled catalogue), not a count of unique people or verified distinct identities. The Bible metric is the general canon book count, not a character-specific metric.

## Files changed
- `lib/main.dart` — rebuilt `_NorthCompanionComposition`.
- `test/widget_test.dart` — updated desktop companion assertions for the new labels and metrics.
- `docs/MILESTONE_8_IMPLEMENTATION.md` — this implementation record.
- `docs/WAYNORTH_WINDOWS_VISUAL_SPEC.md` — milestone 8 visual and content rules.

## Verification status
The reference image bundled at `docs/reference/waynorth_dashboard_visual_reference.webp` was reopened and inspected during implementation. The source-level layout and widget tests were updated. Flutter/Dart executables are not installed in this execution environment, and network access to GitHub is unavailable; therefore `dart format`, `flutter analyze`, `flutter test`, a live Flutter screenshot, CI, and a push to `main` have **not** been performed. Do not treat this source package as runtime-verified.
