import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waynorth_home_experience/core/motion/waynorth_desktop_transitions.dart';

void main() {
  group('Milestone 18 desktop navigation transitions', () {
    testWidgets('desktop experience dialog opens cleanly', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(1440, 900)),
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => WayNorthDesktopTransitions.showExperienceDialog<void>(
                    context: context,
                    builder: (_) => const Dialog(
                      child: SizedBox(
                        width: 360,
                        height: 180,
                        child: Center(child: Text('Desktop workspace')),
                      ),
                    ),
                  ),
                  child: const Text('Open workspace'),
                ),
              ),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Open workspace'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 420));
      expect(find.text('Desktop workspace'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mobile-sized dialog keeps the standard dialog route', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => WayNorthDesktopTransitions.showExperienceDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(title: Text('Standard dialog')),
                  ),
                  child: const Text('Open dialog'),
                ),
              ),
            ),
          ),
        ),
      ));

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Standard dialog'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('workspace content swaps with stable keyed children', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: _WorkspaceSwapHarness()),
      ));
      expect(find.text('Journey'), findsOneWidget);
      await tester.tap(find.text('Next workspace'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 340));
      expect(find.text('People'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

class _WorkspaceSwapHarness extends StatefulWidget {
  const _WorkspaceSwapHarness();
  @override
  State<_WorkspaceSwapHarness> createState() => _WorkspaceSwapHarnessState();
}

class _WorkspaceSwapHarnessState extends State<_WorkspaceSwapHarness> {
  String current = 'Journey';

  @override
  Widget build(BuildContext context) => Column(children: [
        ElevatedButton(
          onPressed: () => setState(() => current = 'People'),
          child: const Text('Next workspace'),
        ),
        Expanded(
          child: WayNorthDesktopTransitions.workspaceContent(
            keyValue: current,
            child: Center(child: Text(current)),
          ),
        ),
      ]);
}
