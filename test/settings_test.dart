import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tessera_settings/main.dart';

void main() {
  testWidgets(
      'System Settings renders all 8 categories, live Game Telemetry HUD, and D-Pad navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TesseraSettingsApp());
    await tester.pumpAndSettle();

    expect(find.text('System Settings'), findsOneWidget);
    expect(find.text('Picture'), findsWidgets);
    expect(find.text('Gaming'), findsOneWidget);
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('OLED'), findsOneWidget);
    expect(find.text('HDMI Inputs'), findsOneWidget);
    expect(find.text('Network'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    expect(find.text('Mode'), findsOneWidget);
    expect(find.text('OLED Brightness'), findsOneWidget);
    expect(find.textContaining('HDMI 2 · Gaming PC'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('HDMI 2 · Gaming PC'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('G-SYNC'), findsWidgets);
    expect(find.text('4K HDR10'), findsOneWidget);
    expect(find.text('Game Optimizer'), findsOneWidget);
    expect(find.text('144Hz Mode'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.textContaining('HDMI 2 · Gaming PC'), findsNothing);
    expect(find.text('Volume'), findsOneWidget);
    expect(find.text('Sound Out'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Display Off'), findsOneWidget);
    expect(find.text('Turn Off Display'), findsOneWidget);
    expect(find.text('Pixel Shift'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
  });
}
