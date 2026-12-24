import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/logic/amount_editor.dart';

void main() {
  test('first digit replaces the preset', () {
    final editor = AmountEditor(2800);
    expect(editor.display, '28.00');
    editor.pushDigit(3);
    expect(editor.cents, 300);
    expect(editor.display, '3.00');
    editor.pushDigit(5);
    expect(editor.cents, 3500);
  });

  test('decimal entry keeps the trailing dot', () {
    final editor = AmountEditor(0);
    editor
      ..pushDigit(1)
      ..pushDigit(2)
      ..pushDot()
      ..pushDigit(5);
    expect(editor.display, '12.5');
    expect(editor.cents, 1250);
    editor.pushDigit(9);
    expect(editor.cents, 1259);
    editor.pushDigit(9);
    expect(editor.cents, 1259);
  });

  test('steps nudge yuan and the next digit replaces again', () {
    final editor = AmountEditor(2800);
    editor.addCents(100);
    expect(editor.cents, 2900);
    editor.pushDigit(4);
    expect(editor.cents, 400);
  });

  test('cannot go below zero or above the cap', () {
    final editor = AmountEditor(50);
    editor.addCents(-100);
    expect(editor.cents, 0);
    editor.addCents(kMaxCents + 500);
    expect(editor.cents, kMaxCents);
  });

  test('backspace edits the current text', () {
    final editor = AmountEditor(2800);
    editor.backspace();
    expect(editor.text, '28.0');
    editor.backspace();
    editor.backspace();
    expect(editor.text, '28');
    expect(editor.cents, 2800);
  });

  test('groups thousands', () {
    expect(yuanLabel(128000), '1,280.00');
    expect(yuanLabel(2800, group: false), '28.00');
  });
}
