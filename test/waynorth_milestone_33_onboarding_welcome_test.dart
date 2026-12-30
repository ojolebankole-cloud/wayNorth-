import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/onboarding/waynorth_onboarding_welcome_screen.dart';

void main() {
  group('WAY/NORTH milestone 33 local-time scene selection', () {
    test('selects sunrise from 05:00 inclusive to 07:00 exclusive', () {
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 5, 0)),
        WayNorthDayPhase.sunrise,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 6, 59)),
        WayNorthDayPhase.sunrise,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 7, 0)),
        WayNorthDayPhase.sunny,
      );
    });

    test('selects sunny daytime from 07:00 inclusive to 16:00 exclusive', () {
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 7, 0)),
        WayNorthDayPhase.sunny,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 15, 59)),
        WayNorthDayPhase.sunny,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 16, 0)),
        WayNorthDayPhase.evening,
      );
    });

    test('selects evening from 16:00 inclusive to 19:00 exclusive', () {
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 16, 0)),
        WayNorthDayPhase.evening,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 18, 59)),
        WayNorthDayPhase.evening,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 19, 0)),
        WayNorthDayPhase.night,
      );
    });

    test('selects night across midnight until 05:00', () {
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 1, 19, 0)),
        WayNorthDayPhase.night,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 2, 0, 0)),
        WayNorthDayPhase.night,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 2, 4, 59)),
        WayNorthDayPhase.night,
      );
      expect(
        wayNorthDayPhaseAt(DateTime(2026, 1, 2, 5, 0)),
        WayNorthDayPhase.sunrise,
      );
    });
  });
}
