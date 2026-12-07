import 'package:financee/features/shell/add_fab.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late int adds;
  late int assistants;

  Future<void> pump(WidgetTester tester) async {
    adds = 0;
    assistants = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          floatingActionButton: AddFab(
            onAdd: () => adds++,
            onAssistant: () => assistants++,
          ),
        ),
      ),
    );
  }

  testWidgets('un tocco apre il nuovo movimento', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect((adds, assistants), (1, 0));
  });

  testWidgets('tieni premuto e scorri su: apre l\'assistente', (tester) async {
    await pump(tester);
    final center = tester.getCenter(find.byType(FloatingActionButton));
    final gesture = await tester.startGesture(center);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    expect(find.text('Scorri su per l\'assistente'), findsOneWidget);

    await gesture.moveBy(const Offset(0, -40));
    await tester.pump();
    expect(find.text('Scorri su per l\'assistente'), findsOneWidget);
    await gesture.moveBy(const Offset(0, -(AddFab.dragDistance - 30)));
    await tester.pump();
    expect(find.text('Lascia per parlare'), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();
    expect((adds, assistants), (0, 1));
    expect(find.text('Lascia per parlare'), findsNothing);
  });

  testWidgets('tieni premuto e lascia senza scorrere: non apre nulla', (
    tester,
  ) async {
    await pump(tester);
    final center = tester.getCenter(find.byType(FloatingActionButton));
    final gesture = await tester.startGesture(center);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveBy(const Offset(0, -20));
    await gesture.up();
    await tester.pumpAndSettle();
    expect((adds, assistants), (0, 0));
    expect(find.text('Scorri su per l\'assistente'), findsNothing);
  });
}
