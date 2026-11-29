import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

import 'helpers.dart';

class _RtlWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const _RtlWidgetsLocalizations();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}

class _RtlWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _RtlWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    return SynchronousFuture<WidgetsLocalizations>(
      const _RtlWidgetsLocalizations(),
    );
  }

  @override
  bool shouldReload(_RtlWidgetsLocalizationsDelegate old) => false;
}

void main() {
  testWidgets('the Latin layout is not mirrored in a right-to-left app',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [_RtlWidgetsLocalizationsDelegate()],
        home: VirtualKeyboardScaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: VirtualKeyboardInput(
                inputController: TextEditingController(),
              ),
            ),
          ),
        ),
      ),
    );
    await focusField(tester);
    expect(
      Directionality.of(tester.element(keyFinder('q'))),
      TextDirection.rtl,
    );

    expect(
      tester.getCenter(keyFinder('q')).dx,
      lessThan(tester.getCenter(keyFinder('p')).dx),
    );
  });

  testWidgets('the body ends above the keyboard on a device with a safe area',
      (tester) async {
    // 800 x 600 logical pixels with a 34 px home indicator at the bottom.
    final bottomPadding = 34 * tester.view.devicePixelRatio;
    tester.view.padding = FakeViewPadding(bottom: bottomPadding);
    tester.view.viewPadding = FakeViewPadding(bottom: bottomPadding);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: VirtualKeyboardScaffold(
          body: Column(
            children: [
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: 300,
                    child: VirtualKeyboardInput(
                      inputController: TextEditingController(),
                    ),
                  ),
                ),
              ),
              const SizedBox(key: Key('body-bottom'), height: 20),
            ],
          ),
        ),
      ),
    );
    await focusField(tester);

    // The keyboard is 30% of the 600 px height and sits on the safe area.
    final keyboardTop =
        tester.getRect(find.byType(VirtualKeyboardRowWidget).first).top;
    expect(keyboardTop, 600 - 34 - 180);
    expect(
      tester.getRect(find.byKey(const Key('body-bottom'))).bottom,
      lessThanOrEqualTo(keyboardTop),
    );
  });

  testWidgets('extendBody and extendBodyBehindAppBar reach the Scaffold',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VirtualKeyboardScaffold(
          extendBody: true,
          extendBodyBehindAppBar: true,
        ),
      ),
    );

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.extendBody, isTrue);
    expect(scaffold.extendBodyBehindAppBar, isTrue);
  });

  testWidgets('the numeric layout has one backspace that deletes digits',
      (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      buildKeyboardApp(VirtualKeyboardInput(inputController: controller)),
    );
    await focusField(tester);

    await tapKey(tester, '?123');
    expect(keyFinder('⌫'), findsOneWidget);

    await tapKeys(tester, ['1', '2', '⌫']);
    expect(controller.text, '1');
  });

  test('maxKeysOnKeyboards below 10 is rejected with a clear message', () {
    var tooFewKeys = 9;
    expect(
      () => VirtualKeyboardScaffold(maxKeysOnKeyboards: tooFewKeys),
      throwsA(
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('maxKeysOnKeyboards'),
        ),
      ),
    );
    tooFewKeys = 10;
    expect(
      VirtualKeyboardScaffold(maxKeysOnKeyboards: tooFewKeys)
          .maxKeysOnKeyboards,
      10,
    );
  });
}
