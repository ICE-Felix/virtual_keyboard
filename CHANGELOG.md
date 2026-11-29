## 0.1.1

- Fixed the keyboard closing and the whole body being rebuilt from scratch
  whenever the parent of `VirtualKeyboardScaffold` rebuilt.
- Fixed backspace deleting half of an emoji or only the combining mark of a
  letter; it now deletes one whole character.
- Fixed `VirtualKeyboardInput(initialValue: ...)` always failing an assertion.
- Fixed a `VirtualKeyboardInput` without its own controller losing the typed
  text whenever its parent rebuilt; the default controllers are now kept for
  the lifetime of the field and disposed with it.
- Fixed a crash when a key was pressed for a controller that never had a
  caret, or whose scroll controller was not attached, and the text jumping to
  its end after every key even when typing in the middle.
- Fixed every mounted `VirtualKeyboardScaffold` (for example one per route)
  opening its own keyboard for the same focused field. The scaffold that
  contains the field opens it; a field in an app bar, a bottom sheet or a
  dialog is served by the topmost scaffold.
- Fixed the key layout being mirrored in right-to-left locales.
- Fixed the keyboard covering the bottom of the body on devices with a bottom
  safe area (home indicator). While the keyboard is open the body's
  `MediaQuery.padding.bottom` is zero, as with the system keyboard.
- `VirtualKeyboardScaffold.extendBody` and `extendBodyBehindAppBar` are now
  passed on to the `Scaffold`; they were ignored.
- `VirtualKeyboardScaffold.maxKeysOnKeyboards` below 10 now fails with a clear
  assertion instead of one deep inside the keyboard; its documentation now
  says what it is (the width of the key grid).
- Keys are announced by screen readers as buttons, with names for backspace,
  shift, caps lock, space and the layout switch.
- Fixed listeners, controllers and the overlay entry of the keyboard not being
  released when the keyboard closed.
- Documentation: class docs for `VirtualKeyboardScaffold`,
  `VirtualKeyboardInput` and `VirtualKeyboardStyle`, install and usage in the
  README, corrected texts copied from other packages.

- A change to the keyboard height, padding or style of an open keyboard now
  applies immediately.
- Package metadata: description, `issue_tracker`, `topics`; the Flutter
  constraint now states the real minimum, `>=3.24.0` (already implied by the
  Dart `^3.5.3` constraint).

### Changed

- Virtual keys now edit the field the way a hardware keyboard does:
  `inputFormatters`, `maxLength` and `readOnly` are honoured and `onChanged`
  is called. Before, key presses bypassed all of them.
- The numeric layout gained a backspace key.
- The pressed key is no longer highlighted while a field with
  `obscureText: true` is focused, so that passwords cannot be read off the
  keyboard.

## 0.1.0

- Replaced the deprecated `ThemeData.dialogBackgroundColor` with
  `DialogThemeData.backgroundColor` (falls back to `colorScheme.surface`),
  fixing compatibility with Flutter 3.27+ and earning pub.dev static-analysis
  50/50.
- Resolved all remaining analyzer issues (`use_super_parameters`,
  `library_private_types_in_public_api`, `prefer_const_constructors`,
  `sized_box_for_whitespace`) and removed unused fields from the example.
- Added a real test suite (key model + style background-color resolution);
  the previous test file was empty.

## 0.0.3

- Migrated the input text removing toolbarOptions field

## 0.0.2

- Small fixes

## 0.0.1

- Initial release
