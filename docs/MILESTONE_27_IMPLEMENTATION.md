# WAY/NORTH — Milestone 27 Implementation Notes

## Scope
Replaced the desktop dashboard's third insight panel (previously Today's Verse) with the **DID YOU KNOW? / Christian Discovery** feature. The separate Daily Scripture Hero/Verse of the Day section remains unchanged.

## Discovery data
- Local asset: `assets/data/christian_discoveries_808.json`
- Record count: 808
- Stable IDs: `WN-0001` through `WN-0808`, sequential and unique
- Data is bundled with the app for offline dashboard access.
- Dashboard-facing fields include ID, category, short title, dashboard question and dashboard fact.
- The asset also retains the full discovery and supporting context sections for the detail popup and follow-on discovery reading work.
- Composition: 559 master records + 103 first-leg additions (WN-0560..WN-0662) + 146 second-leg additions (WN-0663..WN-0808).
- The 52 revised existing-record snapshots included in the integrated second-leg update were applied over the baseline records so their duplicate-merger enrichments are preserved. The 146 new-entry snapshots in that update match the dedicated new-entry file.

## Dashboard behavior
- Initial discovery is selected from the offline set, excluding recent IDs stored locally.
- Rotation is user initiated via the refresh control; no disruptive auto-rotation.
- The recently displayed IDs are persisted with SharedPreferences (bounded to 24) to reduce repeated discoveries across app launches.
- The discovery card is tappable and opens a scrollable detail dialog.
- Detail fields render conditionally when non-empty.
- The card has accessible button semantics and a descriptive label.

## Mobile preservation
The existing `_mobileDashboard()` source section was compared before and after this milestone and remains byte-for-byte unchanged. The feature replaces only the desktop insight-strip third panel.

## Files changed
- `lib/main.dart`
- `pubspec.yaml`
- `assets/data/christian_discoveries_808.json` (new)
- `docs/MILESTONE_27_IMPLEMENTATION.md` (new)

## Validation performed
- Archive integrity check: passed.
- JSON parse: passed.
- Record count: 808.
- ID continuity and uniqueness: passed (`WN-0001`..`WN-0808`).
- Required category/title/dashboard fact/full discovery fields: present for all 808 records.
- Pubspec asset declaration: present.
- Mobile dashboard source preservation comparison: passed.

Flutter/Dart SDKs were not available in the implementation environment, so `flutter analyze`, widget tests and runtime compilation were not executed. Runtime testing remains for the user's planned final test pass.
