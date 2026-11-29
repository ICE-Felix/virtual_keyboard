import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

import 'helpers.dart';

class _ProbeConfigController extends KeyboardConfigController {
  _ProbeConfigController()
      : super(
          textEditingController: TextEditingController(),
          scrollController: ScrollController(),
        );

  bool get isListenedTo => hasListeners;
}

void main() {
  testWidgets(
      'a parent rebuild keeps text typed into a field without a '
      'controller', (tester) async {
    late StateSetter rebuildParent;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuildParent = setState;
            return VirtualKeyboardScaffold(
              body: Center(
                child: SizedBox(width: 300, child: VirtualKeyboardInput()),
              ),
            );
          },
        ),
      ),
    );
    await focusField(tester);
    await tapKey(tester, 'q');

    rebuildParent(() {});
    await tester.pumpAndSettle();
    await tapKey(tester, 'w');

    expect(find.widgetWithText(TextFormField, 'qw'), findsOneWidget);
  });

  testWidgets('a parent rebuild keeps the keyboard open and the field focused',
      (tester) async {
    final controller = TextEditingController();
    final scrollController = ScrollController();
    late StateSetter rebuildParent;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuildParent = setState;
            return VirtualKeyboardScaffold(
              body: Center(
                child: SizedBox(
                  width: 300,
                  child: VirtualKeyboardInput(
                    inputController: controller,
                    scrollController: scrollController,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await focusField(tester);
    expect(find.byType(VirtualKeyboard), findsOneWidget);

    rebuildParent(() {});
    await tester.pumpAndSettle();

    expect(find.byType(VirtualKeyboard), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
  });

  testWidgets('only the scaffold that owns the focused field opens a keyboard',
      (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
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
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => VirtualKeyboardScaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: VirtualKeyboardInput(
                key: const Key('second-route-field'),
                inputController: TextEditingController(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await focusField(tester, find.byKey(const Key('second-route-field')));

    expect(find.byType(VirtualKeyboard, skipOffstage: false), findsOneWidget);
  });

  testWidgets('the keyboard stops listening to its configuration when removed',
      (tester) async {
    final configuration = _ProbeConfigController();
    await tester.pumpWidget(
      MaterialApp(
        home: KeyboardViewInsets(
          child: Builder(
            builder: (context) => VirtualKeyboard(
              configurationController: configuration,
              insetsState: KeyboardViewInsetsState.of(context),
            ),
          ),
        ),
      ),
    );
    expect(configuration.isListenedTo, isTrue);

    await tester.pumpWidget(const SizedBox());

    expect(configuration.isListenedTo, isFalse);
  });

  testWidgets('open, switch field, close and dispose releases every resource',
      (tester) async {
    final alive = <Object>{};
    void track(ObjectEvent event) {
      final object = event.object;
      if (object.runtimeType != OverlayEntry &&
          object is! VirtualKeyboardController) {
        return;
      }
      if (event is ObjectCreated) alive.add(object);
      if (event is ObjectDisposed) alive.remove(object);
    }

    FlutterMemoryAllocations.instance.addListener(track);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(track));

    await tester.pumpWidget(
      MaterialApp(
        home: VirtualKeyboardScaffold(
          body: Column(
            children: [
              VirtualKeyboardInput(
                key: const Key('first'),
                inputController: TextEditingController(),
              ),
              VirtualKeyboardInput(
                key: const Key('second'),
                inputController: TextEditingController(),
              ),
            ],
          ),
        ),
      ),
    );

    await focusField(tester, find.byKey(const Key('first')));
    await tapKey(tester, 'q');
    await focusField(tester, find.byKey(const Key('second')));
    await tapKey(tester, 'w');
    expect(find.byType(VirtualKeyboard), findsOneWidget);

    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(find.byType(VirtualKeyboard), findsNothing);

    await focusField(tester, find.byKey(const Key('first')));
    expect(find.byType(VirtualKeyboard), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(alive, isEmpty);
  });
}
