import 'package:material_ui/material_ui.dart';

import '../icons.dart';

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.iconKey,
    required this.colorValue,
    this.size = 44,
    this.selected = false,
  });

  final String iconKey;
  final int colorValue;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? color : color.withValues(alpha: 0.14),
      ),
      child: Icon(
        iconFor(iconKey),
        color: selected ? Colors.white : color,
        size: size * 0.46,
      ),
    );
  }
}
