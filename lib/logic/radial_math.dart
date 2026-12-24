import 'dart:math' as math;

/// Sector under a pointer. Index 0 sits at the top and indexes go clockwise.
///
/// [dx] and [dy] are in screen coordinates, where positive y points down.
/// Returns null inside [deadZone], which is the center cancel area.
int? sectorIndex({
  required double dx,
  required double dy,
  required int count,
  required double deadZone,
}) {
  if (count <= 0) return null;
  if (math.sqrt(dx * dx + dy * dy) <= deadZone) return null;
  final angle = math.atan2(dy, dx);
  final tau = math.pi * 2;
  final fromTop = (angle + math.pi / 2) % tau;
  final normalized = fromTop < 0 ? fromTop + tau : fromTop;
  return (normalized / (tau / count)).floor() % count;
}

/// Offset of a ring item. Index 0 is above the center.
math.Point<double> ringOffset({
  required int index,
  required int count,
  required double radius,
}) {
  final angle = -math.pi / 2 + (math.pi * 2 * index / count);
  return math.Point(math.cos(angle) * radius, math.sin(angle) * radius);
}
