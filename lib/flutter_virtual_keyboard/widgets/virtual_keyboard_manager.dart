import 'package:flutter/material.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

class VirtualKeyboardManager extends StatefulWidget {
  const VirtualKeyboardManager({
    super.key,
    required this.child,
    this.decorations,
    this.maxKeys = 10,
    this.maxHeight,
    this.keyPadding = const EdgeInsets.all(8),
    this.keyboardPadding = const EdgeInsets.symmetric(horizontal: 8),
  });

  final Widget child;
  final VirtualKeyboardStyle? decorations;
  final int maxKeys;
  final double? maxHeight;
  final EdgeInsets keyPadding;
  final EdgeInsets keyboardPadding;

  @override
  State<VirtualKeyboardManager> createState() => _VirtualKeyboardManagerState();
}

class _VirtualKeyboardManagerState extends State<VirtualKeyboardManager> {
  KeyboardConfigController? _keyboardController;
  OverlayEntry? _overlayEntry;

  /// Every mounted manager, oldest first. Used to pick the single manager
  /// that opens the keyboard for a focused field.
  static final List<_VirtualKeyboardManagerState> _mounted = [];

  @override
  void initState() {
    super.initState();
    _mounted.add(this);
    FocusManager.instance.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(VirtualKeyboardManager oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The open keyboard reads its configuration from this widget. The overlay
    // cannot be marked dirty while this build is running.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _overlayEntry?.markNeedsBuild();
    });
  }

  @override
  void dispose() {
    _mounted.remove(this);
    FocusManager.instance.removeListener(_onFocusChanged);
    _closeKeyboard();
    _keyboardController?.dispose();
    super.dispose();
  }

  /// Whether [node] belongs to a field below this manager.
  bool _contains(FocusNode node) {
    var isDescendant = false;
    node.context?.visitAncestorElements((ancestor) {
      isDescendant = ancestor == context;
      return !isDescendant;
    });
    return isDescendant;
  }

  /// Whether this manager opens the keyboard for [node], so that exactly one
  /// keyboard shows when several managers are mounted (one per route).
  ///
  /// The innermost manager above the field wins. A field above every manager
  /// (in an app bar, a bottom sheet or a dialog) is served by the manager
  /// mounted last, which is the one on the topmost route.
  bool _owns(FocusNode node) {
    final containing = _mounted.where((manager) => manager._contains(node));
    if (containing.isNotEmpty) {
      return identical(containing.last, this);
    }
    return identical(_mounted.last, this);
  }

  void _onFocusChanged() {
    if (mounted) {
      final primaryFocus = FocusManager.instance.primaryFocus;
      if (primaryFocus is VirtualKeyboardFocusNode && _owns(primaryFocus)) {
        VirtualKeyboardFocusNode virtualKeyboardFocusedNode = primaryFocus;
        if (_keyboardController == null) {
          _keyboardController = KeyboardConfigController(
            textEditingController:
                virtualKeyboardFocusedNode.textEditingController,
            scrollController: virtualKeyboardFocusedNode.scrollController,
          );
          _openKeyboard(context);
        } else {
          _keyboardController!.changeConfiguration(
            textEditingController:
                virtualKeyboardFocusedNode.textEditingController,
            scrollController: virtualKeyboardFocusedNode.scrollController,
          );
        }
      } else {
        _keyboardController?.dispose();
        _keyboardController = null;
        _closeKeyboard();
      }
    }
  }

  void _openKeyboard(BuildContext parentContext) {
    _closeKeyboard();
    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Localizations.override(
          // Inject the locale of the app, so that the keyboard resolves the
          // same localizations as the focused field.
          context: context,
          locale: Localizations.localeOf(context),
          child: VirtualKeyboard(
            configurationController: _keyboardController!,
            insetsState: KeyboardViewInsetsState.of(parentContext),
            decorations: widget.decorations,
            maxKeys: widget.maxKeys,
            maxHeight: widget.maxHeight,
            keyPadding: widget.keyPadding,
            keyboardPadding: widget.keyboardPadding,
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeKeyboard() {
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
