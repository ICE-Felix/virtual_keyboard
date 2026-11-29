import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

/// Wraps [input] in the smallest app that shows a virtual keyboard.
Widget buildKeyboardApp(Widget input) {
  return MaterialApp(
    home: VirtualKeyboardScaffold(
      body: Center(
        child: SizedBox(width: 300, child: input),
      ),
    ),
  );
}

/// Finds the key of the open virtual keyboard that shows [label].
Finder keyFinder(String label) {
  return find.descendant(
    of: find.byType(VirtualKeyboard),
    matching: find.text(label),
  );
}

/// Taps a text field so that it gains focus and the keyboard opens.
Future<void> focusField(WidgetTester tester, [Finder? field]) async {
  await tester.tap(field ?? find.byType(TextFormField));
  await tester.pumpAndSettle();
}

/// Taps the key that shows [label] and lets the keyboard react.
Future<void> tapKey(WidgetTester tester, String label) async {
  await tester.tap(keyFinder(label));
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pumpAndSettle();
}

/// Taps the keys that show [labels], one after the other.
Future<void> tapKeys(WidgetTester tester, List<String> labels) async {
  for (final label in labels) {
    await tapKey(tester, label);
  }
}
