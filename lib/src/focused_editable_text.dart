import 'package:flutter/widgets.dart';

/// Returns the [EditableTextState] of the focused field that edits
/// [controller], or null when the focused node does not belong to such a
/// field (for example a custom field that does not use [EditableText]).
EditableTextState? focusedEditableTextFor(TextEditingController controller) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;

  EditableTextState? state;
  if (context is StatefulElement && context.state is EditableTextState) {
    state = context.state as EditableTextState;
  } else {
    state = context.findAncestorStateOfType<EditableTextState>();
  }

  if (state == null || !state.mounted) return null;
  if (!identical(state.widget.controller, controller)) return null;
  return state;
}
