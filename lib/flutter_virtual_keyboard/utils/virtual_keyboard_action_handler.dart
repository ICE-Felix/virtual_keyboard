import 'package:flutter/material.dart';
import 'package:flutter_virtual_keyboard/src/focused_editable_text.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

extension VirtualKeyboardActionHandler on VirtualKeyboardController {
  void handleKeyTap(
    VirtualKeyboardKey key,
  ) {
    switch (key) {
      case VirtualKeyboardKey.backspace:
        _handleBackspace();
        break;
      case VirtualKeyboardKey.numericKey:
        changeKeyboard();
        break;
      case VirtualKeyboardKey.shift:
        toggleShift();
        break;
      case VirtualKeyboardKey.caps:
        toggleCaps();
        break;
      case VirtualKeyboardKey.enter:
        _handleEnter();
        break;
      default:
        _insertText(getFormattedKeyValue(key.value));
        resetShift();
    }
  }

  /// The selection to edit; a controller that never had a caret (an invalid
  /// selection) is edited at the end of its text.
  TextSelection get _selection {
    final selection = textEditingController.selection;
    if (selection.isValid) return selection;
    return TextSelection.collapsed(offset: textEditingController.text.length);
  }

  void _handleBackspace() {
    final text = textEditingController.text;
    final selection = _selection;
    String newText = text;
    int cursorPosition = selection.start;

    if (selection.baseOffset != selection.extentOffset && selection.isValid) {
      newText = text.replaceRange(selection.start, selection.end, '');
      cursorPosition = selection.start;
    } else if (selection.start > 0) {
      // Delete a whole grapheme cluster (an emoji, a letter with its
      // combining marks), never a part of one.
      final before =
          text.substring(0, selection.start).characters.skipLast(1).string;
      newText = before + text.substring(selection.start);
      cursorPosition = before.length;
    }

    _updateTextController(newText, cursorPosition);
  }

  void _handleEnter() {
    // Enter key action here
  }

  void _insertText(String value) {
    final text = textEditingController.text;
    final selection = _selection;
    final newText = text.replaceRange(selection.start, selection.end, value);
    final cursorPosition = selection.start + value.length;

    _updateTextController(newText, cursorPosition);
  }

  void _updateTextController(
    String text,
    int cursorPosition,
  ) {
    final value = TextEditingValue(
      text: text,
      selection:
          TextSelection.collapsed(offset: cursorPosition.clamp(0, text.length)),
    );

    // Route the edit through the focused field, so that it applies its input
    // formatters and length limit and reports the change like a hardware
    // keyboard would.
    final editableText = focusedEditableTextFor(textEditingController);
    if (editableText != null) {
      if (editableText.widget.readOnly) return;
      editableText.userUpdateTextEditingValue(
        value,
        SelectionChangedCause.keyboard,
      );
      return;
    }

    textEditingController.value = value;

    // A field without an EditableText does not reveal the caret itself, so
    // follow the text when typing at its end.
    final scrollController = this.scrollController;
    if (scrollController != null && cursorPosition >= text.length) {
      Future.delayed(
        const Duration(
          milliseconds: 5,
        ),
        () {
          if (!scrollController.hasClients) return;
          scrollController.jumpTo(scrollController.position.maxScrollExtent);
        },
      );
    }
  }
}
