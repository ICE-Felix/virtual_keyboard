import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

import 'helpers.dart';

void main() {
  testWidgets('a field in the app bar of the scaffold gets a keyboard',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: VirtualKeyboardScaffold(
          appBar: AppBar(
            title: SizedBox(
              width: 300,
              child: VirtualKeyboardInput(inputController: controller),
            ),
          ),
          body: const SizedBox.expand(),
        ),
      ),
    );

    await focusField(tester);

    expect(find.byType(VirtualKeyboard), findsOneWidget);
  });

  testWidgets('a field in a dialog opened from the body gets one keyboard',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: VirtualKeyboardScaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(
                    child: SizedBox(
                      width: 300,
                      child: VirtualKeyboardInput(inputController: controller),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await focusField(tester);

    expect(
      find.byType(VirtualKeyboard, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('a body with its own SafeArea ends exactly at the keyboard',
      (tester) async {
    // 800 x 600 logical pixels with a 34 px home indicator at the bottom.
    final bottomPadding = 34 * tester.view.devicePixelRatio;
    tester.view.padding = FakeViewPadding(bottom: bottomPadding);
    tester.view.viewPadding = FakeViewPadding(bottom: bottomPadding);
    addTearDown(tester.view.reset);
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: VirtualKeyboardScaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 300,
                      child: VirtualKeyboardInput(inputController: controller),
                    ),
                  ),
                ),
                const SizedBox(key: Key('body-bottom'), height: 10),
              ],
            ),
          ),
        ),
      ),
    );
    await focusField(tester);

    // The keyboard is 30% of the 600 px height and sits on the safe area.
    expect(
      tester.getRect(find.byKey(const Key('body-bottom'))).bottom,
      600 - 34 - 180,
    );
  });

  testWidgets('a new keyboard height applies while the keyboard is open',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    late StateSetter rebuildParent;
    var keyboardHeight = 200.0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuildParent = setState;
            return VirtualKeyboardScaffold(
              maxHeightOfKeyboards: keyboardHeight,
              body: Center(
                child: SizedBox(
                  width: 300,
                  child: VirtualKeyboardInput(inputController: controller),
                ),
              ),
            );
          },
        ),
      ),
    );
    await focusField(tester);
    expect(
      tester.getRect(find.byType(VirtualKeyboardRowWidget).first).top,
      600 - 200,
    );

    rebuildParent(() => keyboardHeight = 300);
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.byType(VirtualKeyboardRowWidget).first).top,
      600 - 300,
    );
  });
}
