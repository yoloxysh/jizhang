import 'package:material_ui/material_ui.dart';

import '../logic/amount_editor.dart';
import '../theme.dart';

class MoneyText extends StatelessWidget {
  const MoneyText(
    this.cents, {
    super.key,
    this.size = 40,
    this.color,
    this.group = true,
  });

  final int cents;
  final double size;
  final Color? color;
  final bool group;

  @override
  Widget build(BuildContext context) {
    return Text(
      '¥${yuanLabel(cents, group: group)}',
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? LedgerColors.ink,
        height: 1.05,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
