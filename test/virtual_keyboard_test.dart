import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_virtual_keyboard/virtual_keyboard.dart';

void main() {
  group('VirtualKeyboardKey', () {
    test('text layout has 4 rows and starts with the q..p row', () {
      final rows = VirtualKeyboardKey.textKeyboardKeys;
      expect(rows.length, 4);
      expect(rows.first.length, 10);
      expect(rows.first.first, VirtualKeyboardKey.q);
      expect(rows.first.last, VirtualKeyboardKey.p);
    });

    test('numeric layout has 4 rows', () {
      expect(VirtualKeyboardKey.numericKeyboardKeys.length, 4);
      expect(VirtualKeyboardKey.numericKeyboardKeys.first.first,
          VirtualKeyboardKey.seven);
    });
  });
}
