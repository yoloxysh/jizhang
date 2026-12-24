import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/logic/report_math.dart';
import 'package:jizhang/models.dart';

CategoryItem category(int id, String name) {
  return CategoryItem(
    id: id,
    name: name,
    iconKey: 'other',
    colorValue: 0xFF000000,
    presetCents: 100,
    sortOrder: id,
  );
}

ExpenseItem expense(int id, CategoryItem category, int cents, DateTime when) {
  return ExpenseItem(
    id: id,
    categoryId: category.id,
    amountCents: cents,
    occurredAt: when,
    category: category,
  );
}

void main() {
  test('summarize merges categories and sorts by amount', () {
    final food = category(1, '餐饮');
    final ride = category(2, '通勤');
    final sums = summarize([
      expense(1, food, 2800, DateTime(2026, 1, 8, 12)),
      expense(2, ride, 400, DateTime(2026, 1, 8, 8)),
      expense(3, food, 1500, DateTime(2026, 1, 8, 19)),
    ]);
    expect(
      totalCents(
        sums.map((sum) => expense(0, sum.category, sum.cents, DateTime(2026))),
      ),
      4700,
    );
    expect(sums.map((sum) => sum.category.name), ['餐饮', '通勤']);
    expect(sums.first.cents, 4300);
    expect(shareLabel(4300, 4700), '91%');
  });

  test('groupByDay keeps newest days first', () {
    final food = category(1, '餐饮');
    final groups = groupByDay([
      expense(1, food, 100, DateTime(2026, 1, 7, 9)),
      expense(2, food, 200, DateTime(2026, 1, 8, 9)),
      expense(3, food, 300, DateTime(2026, 1, 8, 21)),
    ]);
    expect(groups, hasLength(2));
    expect(groups.first.day, DateTime(2026, 1, 8));
    expect(groups.first.totalCents, 500);
    expect(groups.first.items, hasLength(2));
  });
}
