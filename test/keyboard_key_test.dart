import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

import 'helpers.dart';

Color? _keyColor(WidgetTester tester, String label) {
  final container = tester.widget<AnimatedContainer>(
    find
        .ancestor(
          of: keyFinder(label),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );
  return (container.decoration! as BoxDecoration).color;
}

void main() {
  group('semantics', () {
    testWidgets('symbol keys are buttons with a spoken name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildKeyboardApp(
          VirtualKeyboardInput(inputController: TextEditingController()),
        ),
      );
      await focusField(tester);

      const names = {
        '⌫': 'Backspace',
        '⇧': 'Shift',
        'CAPS': 'Caps lock',
        '␣': 'Space',
        '?123': 'Switch keyboard layout',
      };
      for (final MapEntry(key: glyph, value: name) in names.entries) {
        expect(
          tester.getSemantics(keyFinder(glyph)),
          matchesSemantics(isButton: true, hasTapAction: true, label: name),
          reason: 'key "$glyph"',
        );
      }
      handle.dispose();
    });

    testWidgets('a letter key is a button labelled with its letter',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildKeyboardApp(
          VirtualKeyboardInput(inputController: TextEditingController()),
        ),
      );
      await focusField(tester);

      expect(
        tester.getSemantics(keyFinder('q')),
        matchesSemantics(isButton: true, hasTapAction: true, label: 'q'),
      );
      handle.dispose();
    });
  });

  group('pressed-key highlight', () {
    testWidgets('uses the colours of the given style', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: VirtualKeyboardScaffold(
            keyboardDecorations: VirtualKeyboardStyle(
              keyColor: const Color(0xFF112233),
              keyPressedColor: const Color(0xFF445566),
            ),
            body: VirtualKeyboardInput(
              inputController: TextEditingController(),
            ),
          ),
        ),
      );
      await focusField(tester);
      expect(_keyColor(tester, 'q'), const Color(0xFF112233));

      final gesture = await tester.startGesture(
        tester.getCenter(keyFinder('q')),
      );
      await tester.pump();

      expect(_keyColor(tester, 'q'), const Color(0xFF445566));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 10));
    });

    testWidgets('is hidden while an obscured field is focused', (tester) async {
      await tester.pumpWidget(
        buildKeyboardApp(
          VirtualKeyboardInput(
            inputController: TextEditingController(),
            obscureText: true,
          ),
        ),
      );
      await focusField(tester);
      final idleColor = _keyColor(tester, 'q');

      final gesture = await tester.startGesture(
        tester.getCenter(keyFinder('q')),
      );
      await tester.pump();

      expect(_keyColor(tester, 'q'), idleColor);
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 10));
    });
  });
}
