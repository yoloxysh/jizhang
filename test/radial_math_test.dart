import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/logic/radial_math.dart';

void main() {
  test('sectors start at the top and move clockwise', () {
    expect(sectorIndex(dx: 0, dy: -80, count: 8, deadZone: 20), 0);
    expect(sectorIndex(dx: 80, dy: 0, count: 8, deadZone: 20), 2);
    expect(sectorIndex(dx: 0, dy: 80, count: 8, deadZone: 20), 4);
    expect(sectorIndex(dx: -80, dy: 0, count: 8, deadZone: 20), 6);
  });

  test(
    'the center is a cancel zone and a slight clockwise move stays on top',
    () {
      expect(sectorIndex(dx: 8, dy: -4, count: 8, deadZone: 20), isNull);
      expect(sectorIndex(dx: 12, dy: -80, count: 8, deadZone: 20), 0);
      expect(sectorIndex(dx: -12, dy: -80, count: 8, deadZone: 20), 7);
    },
  );

  test('the first item sits above the center', () {
    final point = ringOffset(index: 0, count: 8, radius: 100);
    expect(point.x.abs(), lessThan(0.001));
    expect(point.y, closeTo(-100, 0.001));
    final right = ringOffset(index: 2, count: 8, radius: 100);
    expect(right.x, closeTo(100, 0.001));
    expect(right.y.abs(), lessThan(0.001));
  });
}
