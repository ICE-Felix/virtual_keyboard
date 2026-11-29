# Virtual Keyboard Package

This package provides a virtual keyboard that can be integrated into web and desktop applications. It allows users to input text without the need for a physical keyboard, which is particularly useful for touch screen devices or accessibility purposes.

## Install

```sh
flutter pub add flutter_virtual_keyboard
```

## Usage

Use `VirtualKeyboardScaffold` in place of `Scaffold` and `VirtualKeyboardInput`
in place of `TextFormField`. The keyboard opens when the field gains focus and
closes when it loses it.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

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
```

## Rules

- A `VirtualKeyboardInput` must be placed below a `VirtualKeyboardScaffold`.
  The scaffold owns the keyboard; a field outside of one never gets a keyboard.
- A field in the scaffold's app bar, bottom sheet or in a dialog also gets the
  keyboard of the topmost scaffold.
- When you pass your own `TextEditingController` (or `ScrollController`),
  create it in a `State`, as in the example. A controller created inside
  `build` is a new one on every rebuild, and the field loses focus. Without a
  controller the field keeps one of its own.
- Text typed with the virtual keys goes through the field like text from a
  hardware keyboard: `inputFormatters`, `maxLength` and `readOnly` are
  honoured and `onChanged` is called.

## Styling

Pass a `VirtualKeyboardStyle` to `VirtualKeyboardScaffold.keyboardDecorations`
to change the colours and text style of the keys. Values that are left out
come from the app theme.
