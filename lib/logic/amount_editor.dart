const kMaxCents = 99999999;

/// Yuan amount editor. Digits replace the preset on the first tap, then append.
class AmountEditor {
  AmountEditor([int cents = 0]) : text = plainCents(cents), overwrite = true;

  String text;
  bool overwrite;

  static String plainCents(int cents) {
    final safe = cents.clamp(0, kMaxCents);
    final yuan = safe ~/ 100;
    final fen = (safe % 100).toString().padLeft(2, '0');
    return '$yuan.$fen';
  }

  int get cents {
    final parsed = _parse(text);
    if (parsed > kMaxCents) return kMaxCents;
    return parsed;
  }

  /// Shows the in-progress decimal exactly, and whole amounts with two places.
  String get display {
    if (text.contains('.')) return text;
    return plainCents(cents);
  }

  void pushDigit(int digit) {
    if (digit < 0 || digit > 9) return;
    if (overwrite) {
      text = '$digit';
      overwrite = false;
      return;
    }
    final dot = text.indexOf('.');
    if (dot == -1) {
      if (text == '0') {
        text = '$digit';
        return;
      }
      if (text.length >= 6) return;
      text = '$text$digit';
      return;
    }
    if (text.substring(dot + 1).length >= 2) return;
    text = '$text$digit';
  }

  void pushDot() {
    if (overwrite) {
      text = '0.';
      overwrite = false;
      return;
    }
    if (text.contains('.')) return;
    text = text.isEmpty ? '0.' : '$text.';
  }

  void backspace() {
    overwrite = false;
    if (text.isEmpty || text == '0') {
      text = '0';
      return;
    }
    text = text.substring(0, text.length - 1);
    if (text.isEmpty) text = '0';
  }

  void addCents(int delta) {
    final next = (cents + delta).clamp(0, kMaxCents);
    text = plainCents(next);
    overwrite = true;
  }
}

int _parse(String raw) {
  if (raw.isEmpty || raw == '.') return 0;
  final parts = raw.split('.');
  final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]) ?? 0;
  var fraction = 0;
  if (parts.length > 1 && parts[1].isNotEmpty) {
    var frac = parts[1];
    if (frac.length == 1) frac = '${frac}0';
    if (frac.length > 2) frac = frac.substring(0, 2);
    fraction = int.tryParse(frac) ?? 0;
  }
  return whole * 100 + fraction;
}

String yuanLabel(int cents, {bool group = true}) {
  final negative = cents < 0;
  final value = cents.abs();
  final yuan = value ~/ 100;
  final fen = (value % 100).toString().padLeft(2, '0');
  final head = group ? _group(yuan) : '$yuan';
  return '${negative ? '-' : ''}$head.$fen';
}

String _group(int yuan) {
  final text = yuan.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) buffer.write(',');
    buffer.write(text[i]);
  }
  return buffer.toString();
}
