enum TerminalMouseButton {
  left(id: 0),

  middle(id: 1),

  right(id: 2),

  wheelUp(id: 64, isWheel: true),

  wheelDown(id: 65, isWheel: true),

  wheelLeft(id: 66, isWheel: true),

  wheelRight(id: 67, isWheel: true),
  ;

  /// The id that is used to report a button press or release to the terminal.
  ///
  /// In the X11 mouse protocol the low two bits select the button (0=left,
  /// 1=middle, 2=right, 3=release) and higher bits are flags: +4 Shift, +8 Meta,
  /// +16 Control, +32 motion, +64 wheel. So a mouse-wheel event is `64 | n`
  /// (wheel up = 64, down = 65, left = 66, right = 67) — NOT `64 + 4`, which
  /// would set the Shift modifier and make receivers (e.g. tmux) treat it as
  /// `S-WheelUp` and ignore it.
  final int id;

  /// Whether this button is a mouse wheel button.
  final bool isWheel;

  const TerminalMouseButton({required this.id, this.isWheel = false});
}
