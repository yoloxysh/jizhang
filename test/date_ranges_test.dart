import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/logic/date_ranges.dart';

void main() {
  final thursday = DateTime(2026, 1, 8, 15, 4);

  test('week starts on Monday and ends on Sunday', () {
    final range = weekRange(thursday);
    expect(range.start, DateTime(2026, 1, 5));
    expect(range.end.year, 2026);
    expect(range.end.month, 1);
    expect(range.end.day, 11);
    expect(range.end.hour, 23);
    expect(range.contains(DateTime(2026, 1, 11, 23, 59)), isTrue);
    expect(range.contains(DateTime(2026, 1, 12, 0, 0)), isFalse);
  });

  test('month range covers February 2026', () {
    final range = monthRange(DateTime(2026, 2, 10));
    expect(range.start, DateTime(2026, 2, 1));
    expect(range.end.day, 28);
  });

  test('custom range swaps reversed dates and includes both days', () {
    final range = customRange(
      DateTime(2026, 3, 4, 22),
      DateTime(2026, 3, 2, 1),
    );
    expect(range.start, DateTime(2026, 3, 2));
    expect(range.end.day, 4);
    expect(range.end.hour, 23);
  });

  test('labels the current day, week, and month', () {
    final now = DateTime(2026, 1, 8, 9);
    final day = reportLabels(
      period: ReportPeriod.day,
      anchor: now,
      now: now,
      range: dayRange(now),
    );
    expect(day.title, '今天');
    expect(day.subtitle, contains('周四'));

    final week = reportLabels(
      period: ReportPeriod.week,
      anchor: now,
      now: now,
      range: weekRange(now),
    );
    expect(week.title, '本周');

    final month = reportLabels(
      period: ReportPeriod.month,
      anchor: now,
      now: now,
      range: monthRange(now),
    );
    expect(month.title, '本月');
  });

  test('next is blocked on the current period', () {
    final now = DateTime(2026, 1, 8);
    expect(canMoveNext(ReportPeriod.day, now, now), isFalse);
    expect(
      canMoveNext(ReportPeriod.day, now.subtract(const Duration(days: 1)), now),
      isTrue,
    );
    expect(canMoveNext(ReportPeriod.custom, now, now), isFalse);
  });
}
