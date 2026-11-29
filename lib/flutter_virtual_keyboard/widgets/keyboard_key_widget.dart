import 'package:flutter/material.dart';
import 'package:flutter_virtual_keyboard/src/focused_editable_text.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

class KeyboardKeyWidget extends StatefulWidget {
  const KeyboardKeyWidget({
    super.key,
    required this.keyboardKey,
    required this.virtualKeyboardController,
    required this.onTap,
    this.onDoubleTap,
    required this.style,
  });

  final VirtualKeyboardKey keyboardKey;
  final VirtualKeyboardStyle style;
  final VirtualKeyboardController virtualKeyboardController;
  final void Function() onTap;
  final void Function()? onDoubleTap;

  @override
  State<KeyboardKeyWidget> createState() => _KeyboardKeyWidgetState();
}

class _KeyboardKeyWidgetState extends State<KeyboardKeyWidget> {
  bool isHover = false;
  bool isPressed = false;

  @override
  void initState() {
    super.initState();
  }

  /// What a screen reader announces for this key: a name for the symbol
  /// keys, the displayed text for all the others.
  String get _semanticLabel {
    switch (widget.keyboardKey) {
      case VirtualKeyboardKey.backspace:
        return 'Backspace';
      case VirtualKeyboardKey.shift:
        return 'Shift';
      case VirtualKeyboardKey.caps:
        return 'Caps lock';
      case VirtualKeyboardKey.spacebar:
        return 'Space';
      case VirtualKeyboardKey.enter:
        return 'Enter';
      case VirtualKeyboardKey.numericKey:
        return 'Switch keyboard layout';
      default:
        return widget.virtualKeyboardController
            .getFormattedDisplayValue(widget.keyboardKey.displayValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: _semanticLabel,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: _buildKey(context),
    );
  }

  /// Whether the focused field hides its text (a password). Highlighting the
  /// pressed key would show the typed characters to anyone watching.
  bool get _isTypingObscuredText {
    final editableText = focusedEditableTextFor(
      widget.virtualKeyboardController.textEditingController,
    );
    return editableText?.widget.obscureText ?? false;
  }

  Widget _buildKey(BuildContext context) {
    final showPressed = isPressed && !_isTypingObscuredText;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (details) {
        setState(() {
          isPressed = true;
        });
      },
      onTapUp: (details) {
        setState(() {
          isPressed = false;
        });
      },
      onTapCancel: () {
        setState(() {
          isPressed = false;
        });
      },
      child: MouseRegion(
        onEnter: (event) {
          setState(() {
            isHover = true;
          });
        },
        onExit: (event) {
          setState(() {
            isHover = false;
          });
        },
        child: AnimatedContainer(
          height: double.maxFinite,
          decoration:
              (widget.style.keyDecorations ?? const BoxDecoration()).copyWith(
            color: showPressed
                ? widget.style.keyPressedColor
                : isHover
                    ? widget.style.keyHoverColor
                    : widget.style.keyColor,
          ),
          duration: const Duration(milliseconds: 100),
          child: Center(
            child: Text(
                widget.virtualKeyboardController
                    .getFormattedDisplayValue(widget.keyboardKey.displayValue),
                style: widget.style.keysTextStyle),
          ),
        ),
      ),
    );
  }
}
