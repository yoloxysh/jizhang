import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../logic/amount_editor.dart';
import '../logic/radial_math.dart';
import '../models.dart';
import '../theme.dart';

const _buttonRadius = 48.0;
const _itemExtent = 68.0;
const _hold = Duration(milliseconds: 320);

class RadialPad extends StatefulWidget {
  const RadialPad({
    super.key,
    required this.categories,
    required this.onTap,
    required this.onSelected,
  });

  final List<CategoryItem> categories;
  final VoidCallback onTap;
  final ValueChanged<CategoryItem> onSelected;

  @override
  State<RadialPad> createState() => _RadialPadState();
}

class _RadialPadState extends State<RadialPad>
    with SingleTickerProviderStateMixin {
  late final AnimationController _open;
  Timer? _timer;
  OverlayEntry? _entry;
  int? _pointer;
  Offset _downPosition = Offset.zero;
  Offset _center = Offset.zero;
  int? _hover;
  double _radius = 120;
  var _armed = false;
  var _moved = false;

  @override
  void initState() {
    super.initState();
    _open = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    )..addListener(_markOverlay);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _entry?.remove();
    _entry = null;
    _open.dispose();
    super.dispose();
  }

  void _markOverlay() => _entry?.markNeedsBuild();

  void _down(PointerDownEvent event) {
    if (_pointer != null) return;
    final box = context.findRenderObject()! as RenderBox;
    final local = box.globalToLocal(event.position);
    final center = box.size.center(Offset.zero);
    if ((local - center).distance > _buttonRadius) return;
    _pointer = event.pointer;
    _downPosition = event.position;
    _moved = false;
    _timer?.cancel();
    _timer = Timer(_hold, () {
      if (!mounted || _pointer == null || widget.categories.isEmpty) return;
      _arm();
    });
  }

  void _arm() {
    final box = context.findRenderObject()! as RenderBox;
    final global = box.localToGlobal(box.size.center(Offset.zero));
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject()! as RenderBox;
    _center = overlayBox.globalToLocal(global);
    _hover = null;
    _armed = true;
    _open.forward(from: 0);
    _buzz(HapticFeedback.mediumImpact());
    _entry ??= OverlayEntry(builder: _buildOverlay);
    if (!_entry!.mounted) overlay.insert(_entry!);
    setState(() {});
  }

  void _move(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    if (!_armed) {
      if ((event.position - _downPosition).distance > 18) {
        _moved = true;
        _timer?.cancel();
      }
      return;
    }
    final overlayBox =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final delta = overlayBox.globalToLocal(event.position) - _center;
    final index = sectorIndex(
      dx: delta.dx,
      dy: delta.dy,
      count: widget.categories.length,
      deadZone: _buttonRadius + 10,
    );
    if (index == _hover) return;
    _hover = index;
    if (index != null) _buzz(HapticFeedback.selectionClick());
    _entry?.markNeedsBuild();
  }

  void _up(PointerUpEvent event) {
    if (event.pointer != _pointer) return;
    _finish(cancelled: false);
  }

  void _cancel(PointerCancelEvent event) {
    if (event.pointer != _pointer) return;
    _finish(cancelled: true);
  }

  void _finish({required bool cancelled}) {
    _timer?.cancel();
    final armed = _armed;
    final hover = _hover;
    final moved = _moved;
    _pointer = null;
    if (armed) {
      _disarm();
      if (!cancelled && hover != null) {
        widget.onSelected(widget.categories[hover]);
      }
      return;
    }
    if (!cancelled && !moved) widget.onTap();
  }

  void _disarm() {
    _armed = false;
    _hover = null;
    _entry?.remove();
    _entry = null;
    _open.value = 0;
    if (mounted) setState(() {});
  }

  void _buzz(Future<void> future) {
    future.then<void>((_) {}, onError: (_) {});
  }

  Widget _buildOverlay(BuildContext context) {
    final scale = Curves.easeOutCubic.transform(_open.value);
    final count = widget.categories.length;
    final hovered = _hover == null ? null : widget.categories[_hover!];
    return IgnorePointer(
      child: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: Color(0x731E1A15))),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(child: _Banner(category: hovered)),
              ),
            ),
          ),
          for (var index = 0; index < count; index++)
            _ringItem(index, count, scale),
        ],
      ),
    );
  }

  Widget _ringItem(int index, int count, double scale) {
    final category = widget.categories[index];
    final point = ringOffset(
      index: index,
      count: count,
      radius: _radius * scale,
    );
    final selected = index == _hover;
    final color = Color(category.colorValue);
    return Positioned(
      left: _center.dx + point.x - _itemExtent / 2,
      top: _center.dy + point.y - _itemExtent / 2,
      width: _itemExtent,
      height: _itemExtent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? color : LedgerColors.card,
          border: Border.all(
            color: selected ? color : color.withValues(alpha: 0.45),
            width: selected ? 0 : 1.4,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x24000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          iconFor(category.iconKey),
          color: selected ? Colors.white : color,
          size: 28,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final limit = math.min(constraints.maxWidth, constraints.maxHeight);
        _radius = math
            .min(128.0, limit / 2 - _itemExtent / 2 - 8)
            .clamp(76.0, 128.0);
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: _cancel,
          child: Center(
            child: Semantics(
              button: true,
              label: '记账。轻点打开金额，长按后拖到分类',
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: _armed ? 84 : 96,
                height: _armed ? 84 : 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: LedgerColors.greenDark,
                  boxShadow: [
                    BoxShadow(
                      color: LedgerColors.greenDark.withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.category});

  final CategoryItem? category;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    final text = category == null
        ? '松手取消'
        : '${category.name} · 预设 ¥${yuanLabel(category.presetCents, group: false)}';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LedgerColors.card,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: LedgerColors.ink,
          ),
        ),
      ),
    );
  }
}
