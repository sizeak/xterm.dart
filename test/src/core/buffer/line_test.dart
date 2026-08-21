import 'package:test/test.dart';
import 'package:xterm/xterm.dart';

void main() {
  group('BufferLine.getText()', () {
    test('should return the text', () {
      final terminal = Terminal();
      terminal.write('Hello World');
      expect(terminal.buffer.lines[0].getText(), 'Hello World');
    });

    test('getText() should support wide characters', () {
      final text = '😀😁😂🤣😃';
      final terminal = Terminal();
      terminal.write(text);
      expect(terminal.buffer.lines[0].getText(), equals(text));
    });

    test('can specify a range', () {
      final terminal = Terminal();
      terminal.write('Hello World');
      expect(terminal.buffer.lines[0].getText(0, 5), 'Hello');
    });

    test('can handle invalid ranges', () {
      final terminal = Terminal();
      terminal.write('Hello World');
      expect(terminal.buffer.lines[0].getText(0, 100), 'Hello World');
    });

    test('can handle negative ranges', () {
      final terminal = Terminal();
      terminal.write('Hello World');
      expect(terminal.buffer.lines[0].getText(-100, 100), 'Hello World');
    });

    test('can handle reversed ranges', () {
      final terminal = Terminal();
      terminal.write('Hello World');
      expect(terminal.buffer.lines[0].getText(5, 0), '');
    });
  });

  group('BufferLine.getTrimmedLength()', () {
    test('can get trimmed length', () {
      final line = BufferLine(10);

      final text = 'ABCDEF';

      for (var i = 0; i < text.length; i++) {
        line.setCodePoint(i, text.codeUnitAt(i));
      }

      expect(line.getTrimmedLength(), equals(text.length));
    });

    test('can get trimmed length with wide characters', () {
      final terminal = Terminal();
      final text = '😀😁😂🤣😃';

      terminal.write(text);

      expect(terminal.buffer.lines[0].getTrimmedLength(), equals(text.length));
    });

    test('can handle length larger than the line', () {
      final line = BufferLine(10);

      final text = 'ABCDEF';

      for (var i = 0; i < text.length; i++) {
        line.setCodePoint(i, text.codeUnitAt(i));
      }

      expect(line.getTrimmedLength(1000), equals(text.length));
    });

    test('can handle negative start', () {
      final line = BufferLine(10);

      final text = 'ABCDEF';

      for (var i = 0; i < text.length; i++) {
        line.setCodePoint(i, text.codeUnitAt(i));
      }

      expect(line.getTrimmedLength(-1000), equals(0));
    });
  });

  group('BufferLine.resize', () {
    test('can resize', () {
      final line = BufferLine(10);

      final text = 'ABCDEF';

      for (var i = 0; i < text.length; i++) {
        line.setCodePoint(i, text.codeUnitAt(i));
      }

      line.resize(20);

      expect(line.length, equals(20));
    });
  });

  group('Buffer.createAnchor', () {
    test('works', () {
      final terminal = Terminal();
      final line = terminal.buffer.lines[3];
      final anchor = line.createAnchor(5);

      terminal.insertLines(5);
      expect(anchor.x, 5);
      expect(anchor.y, 8);

      terminal.buffer.clear();
      expect(line.attached, false);
      expect(anchor.attached, false);
    });
  });

  group('BufferLine.eraseRange()', () {
    test('erasing an empty range at the start of the line does not throw', () {
      // The wide-char fixup looked at `end - 1` before checking that `end`
      // was in range, so an empty range at index 0 indexed cell -1.
      final line = BufferLine(10);
      expect(() => line.eraseRange(0, 0, CursorStyle.empty), returnsNormally);
    });

    test('EL 1 with the cursor at column 0 does not throw', () {
      // The real-world trigger: `CSI 1 K` (erase from line start to the
      // cursor, inclusive) reaches eraseRange(0, cursorX) with cursorX 0.
      // Emitted by agent TUIs that repaint a line from column 0.
      final terminal = Terminal();
      expect(() => terminal.write('\x1b[1K'), returnsNormally);
    });

    test('DCH with the cursor parked past the last column does not throw', () {
      // The cursor stops at viewWidth awaiting a wrap, so a program that fills
      // a line and then deletes characters arrives here.
      final terminal = Terminal();
      terminal.resize(80, 24);
      terminal.write('x' * 80);
      expect(() => terminal.write('\x1b[P'), returnsNormally);
      expect(() => terminal.write('\x1b[3P'), returnsNormally);
      expect(terminal.buffer.lines[0].getText(), 'x' * 80);
    });

    test('EL 1 at column 0 still erases nothing to its left', () {
      final terminal = Terminal();
      terminal.write('Hello\r');
      terminal.write('\x1b[1K');
      expect(terminal.buffer.lines[0].getText().trimRight(), 'Hello');
    });
  });
}
