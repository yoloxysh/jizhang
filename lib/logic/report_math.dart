import '../models.dart';
import 'date_ranges.dart';

class CategorySum {
  const CategorySum({required this.category, required this.cents});

  final CategoryItem category;
  final int cents;
}

class DayGroup {
  const DayGroup({
    required this.day,
    required this.totalCents,
    required this.items,
  });

  final DateTime day;
  final int totalCents;
  final List<ExpenseItem> items;
}

int totalCents(Iterable<ExpenseItem> items) =>
    items.fold(0, (sum, item) => sum + item.amountCents);

List<CategorySum> summarize(List<ExpenseItem> items) {
  final sums = <int, CategorySum>{};
  for (final item in items) {
    final current = sums[item.categoryId];
    sums[item.categoryId] = CategorySum(
      category: item.category,
      cents: (current?.cents ?? 0) + item.amountCents,
    );
  }
  final list = sums.values.toList()
    ..sort((a, b) {
      final byCents = b.cents.compareTo(a.cents);
      if (byCents != 0) return byCents;
      return a.category.sortOrder.compareTo(b.category.sortOrder);
    });
  return list;
}

List<DayGroup> groupByDay(List<ExpenseItem> items) {
  final grouped = <DateTime, List<ExpenseItem>>{};
  for (final item in items) {
    final day = startOfDay(item.occurredAt);
    grouped.putIfAbsent(day, () => []).add(item);
  }
  final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final day in days)
      DayGroup(
        day: day,
        totalCents: totalCents(grouped[day]!),
        items: grouped[day]!,
      ),
  ];
}

String shareLabel(int part, int total) {
  if (total <= 0) return '0%';
  return '${(part * 100 / total).round()}%';
}
