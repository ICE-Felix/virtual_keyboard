import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

import 'helpers.dart';

// Keep this widget identical to the usage example in README.md.
class NamePage extends StatefulWidget {
  const NamePage({super.key});

  @override
  State<NamePage> createState() => _NamePageState();
}

class _NamePageState extends State<NamePage> {
  final TextEditingController _nameController = TextEditingController();
  final ScrollController _nameScrollController = ScrollController();

  @override
  void dispose() {
    _nameController.dispose();
    _nameScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VirtualKeyboardScaffold(
      appBar: AppBar(title: const Text('Your name')),
      body: Center(
        child: SizedBox(
          width: 300,
          child: VirtualKeyboardInput(
            inputController: _nameController,
            scrollController: _nameScrollController,
            decoration: const InputDecoration(labelText: 'Name'),
            maxLength: 20,
            onChanged: (name) => debugPrint('Name: $name'),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('the README usage example types into its field', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: NamePage()));
    await focusField(tester);

    await tapKeys(tester, ['a', 'n', 'a']);

    expect(find.widgetWithText(TextFormField, 'ana'), findsOneWidget);
  });
}
