import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

import 'helpers.dart';

void main() {
  group('typing with the virtual keys', () {
    testWidgets('letters, shift, space and punctuation insert their text',
        (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        buildKeyboardApp(VirtualKeyboardInput(inputController: controller)),
      );
      await focusField(tester);

      await tapKeys(tester, ['⇧', 'Q', 'w', '␣', ',', '.']);

      expect(controller.text, 'Qw ,.');
    });

    testWidgets('maxLength and inputFormatters are honoured', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        buildKeyboardApp(
          VirtualKeyboardInput(
            inputController: controller,
            maxLength: 2,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
      );
      await focusField(tester);

      await tapKeys(tester, ['q', 'w', 'e', 'r']);
      expect(controller.text, '');

      await tapKeys(tester, ['?123', '1', '2', '3']);
      expect(controller.text, '12');
    });

    testWidgets('onChanged fires once per accepted key with the new text',
        (tester) async {
      final changes = <String>[];
      await tester.pumpWidget(
        buildKeyboardApp(
          VirtualKeyboardInput(
            inputController: TextEditingController(),
            onChanged: changes.add,
          ),
        ),
      );
      await focusField(tester);

      await tapKeys(tester, ['q', 'w']);

      expect(changes, ['q', 'qw']);
    });

    testWidgets('a read-only field is not edited', (tester) async {
      final controller = TextEditingController(text: 'abc');
      await tester.pumpWidget(
        buildKeyboardApp(
          VirtualKeyboardInput(inputController: controller, readOnly: true),
        ),
      );
      await focusField(tester);

      await tapKey(tester, 'q');
      expect(controller.text, 'abc');

      await tapKey(tester, '⌫');
      expect(controller.text, 'abc');
    });
  });

  group('backspace', () {
    Future<TextEditingController> pumpFieldWithCaretAtEnd(
      WidgetTester tester,
      String text,
    ) async {
      final controller = TextEditingController(text: text);
      await tester.pumpWidget(
        buildKeyboardApp(VirtualKeyboardInput(inputController: controller)),
      );
      await focusField(tester);
      controller.selection = TextSelection.collapsed(offset: text.length);
      await tester.pump();
      return controller;
    }

    testWidgets('removes a whole emoji, not half of its surrogate pair',
        (tester) async {
      final controller = await pumpFieldWithCaretAtEnd(tester, 'a😀');

      await tapKey(tester, '⌫');

      expect(tester.takeException(), isNull);
      expect(controller.text, 'a');
    });

    testWidgets('removes a precomposed Romanian letter', (tester) async {
      final controller = await pumpFieldWithCaretAtEnd(tester, 'ș');

      await tapKey(tester, '⌫');

      expect(controller.text, '');
    });

    testWidgets('removes a letter together with its combining mark',
        (tester) async {
      // "s" followed by U+0326 COMBINING COMMA BELOW renders as one "ș".
      final controller = await pumpFieldWithCaretAtEnd(tester, 'ș');

      await tapKey(tester, '⌫');

      expect(controller.text, '');
    });
  });

  group('VirtualKeyboardInput.initialValue', () {
    testWidgets('seeds the field when no controller is given', (tester) async {
      await tester.pumpWidget(
        buildKeyboardApp(VirtualKeyboardInput(initialValue: 'abc')),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('abc'), findsOneWidget);
    });
  });

  group('caret and scrolling', () {
    testWidgets('a key tap on a fresh controller appends the text',
        (tester) async {
      final textController = TextEditingController();
      final keyboardController = VirtualKeyboardController(
        textEditingController: textController,
        scrollController: ScrollController(),
      );
      expect(textController.selection.baseOffset, -1);

      keyboardController.handleKeyTap(VirtualKeyboardKey.q);
      await tester.pump(const Duration(milliseconds: 10));

      expect(tester.takeException(), isNull);
      expect(textController.text, 'q');
    });

    testWidgets('typing at the start keeps the caret visible', (tester) async {
      final controller = TextEditingController(
        text: 'a very long line of text that does not fit in the field ' * 3,
      );
      final scrollController = ScrollController();
      await tester.pumpWidget(
        buildKeyboardApp(
          VirtualKeyboardInput(
            inputController: controller,
            scrollController: scrollController,
          ),
        ),
      );
      await focusField(tester);
      controller.selection = const TextSelection.collapsed(offset: 0);
      await tester.pumpAndSettle();
      expect(scrollController.position.maxScrollExtent, greaterThan(0));
      expect(scrollController.offset, 0);

      await tester.tap(keyFinder('q'));
      await tester.pump(const Duration(milliseconds: 10));
      expect(scrollController.offset, 0);
      await tester.pumpAndSettle();

      expect(controller.text, startsWith('qa very long'));
      expect(controller.selection, const TextSelection.collapsed(offset: 1));
      expect(scrollController.offset, 0);
    });
  });
}
