import 'package:test/test.dart';
import 'package:xterm/src/core/mouse/reporter.dart';
import 'package:xterm/xterm.dart';

void main() {
  group('MouseReporter', () {
    test('report() supports normal mode', () {
      final output = MouseReporter.report(
        TerminalMouseButton.left,
        TerminalMouseButtonState.down,
        CellOffset(0, 0),
        MouseReportMode.normal,
      );

      expect(output, equals('\x1B[M !"'));
    });

    test('report() supports utf mode', () {
      final output = MouseReporter.report(
        TerminalMouseButton.left,
        TerminalMouseButtonState.down,
        CellOffset(0, 0),
        MouseReportMode.utf,
      );

      expect(output, equals('\x1B[M !"'));
    });

    test('report() supports sgr mode', () {
      final output = MouseReporter.report(
        TerminalMouseButton.left,
        TerminalMouseButtonState.down,
        CellOffset(0, 0),
        MouseReportMode.sgr,
      );

      expect(output, equals('\x1B[<0;1;1M'));
    });

    test('report() supports urxvt mode', () {
      final output = MouseReporter.report(
        TerminalMouseButton.left,
        TerminalMouseButtonState.down,
        CellOffset(0, 0),
        MouseReportMode.urxvt,
      );

      expect(output, equals('\x1B[32;1;1M'));
    });

    // Mouse-wheel events must use the X11 wheel button codes (64 = up, 65 =
    // down); an incorrect encoding sets a modifier bit (e.g. 68 = Shift+wheel)
    // which receivers such as tmux ignore, breaking scroll-to-copy-mode.
    test('report() encodes wheel up as button 64 in sgr mode', () {
      final output = MouseReporter.report(
        TerminalMouseButton.wheelUp,
        TerminalMouseButtonState.down,
        CellOffset(0, 0),
        MouseReportMode.sgr,
      );

      expect(output, equals('\x1B[<64;1;1M'));
    });

    test('report() encodes wheel down as button 65 in sgr mode', () {
      final output = MouseReporter.report(
        TerminalMouseButton.wheelDown,
        TerminalMouseButtonState.down,
        CellOffset(0, 0),
        MouseReportMode.sgr,
      );

      expect(output, equals('\x1B[<65;1;1M'));
    });

    test('wheel buttons use the 64-based X11 codes without modifier bits', () {
      expect(TerminalMouseButton.wheelUp.id, 64);
      expect(TerminalMouseButton.wheelDown.id, 65);
      expect(TerminalMouseButton.wheelLeft.id, 66);
      expect(TerminalMouseButton.wheelRight.id, 67);
    });
  });
}
