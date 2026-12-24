import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/data/database.dart';
import 'package:jizhang/logic/date_ranges.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('seeds eight categories and filters a day', () async {
    final categories = await database.watchCategories().first;
    expect(categories.map((item) => item.name), [
      '餐饮',
      '通勤',
      '烟酒',
      '购物',
      '日用',
      '娱乐',
      '医疗',
      '其他',
    ]);
    final food = categories.first;
    expect(food.presetCents, 2800);

    final today = DateTime(2026, 12, 24, 12, 30);
    await database.insertExpense(
      categoryId: food.id,
      amountCents: 3200,
      occurredAt: today,
    );
    await database.insertExpense(
      categoryId: categories[1].id,
      amountCents: 400,
      occurredAt: DateTime(2026, 12, 23, 8),
    );

    final range = dayRange(today);
    final rows = await database
        .watchExpenses(start: range.start, end: range.end)
        .first;
    expect(rows, hasLength(1));
    expect(rows.single.amountCents, 3200);
    expect(rows.single.category.name, '餐饮');
    expect(rows.single.occurredAt.isAtSameMomentAs(today), isTrue);
  });

  test('updates, deletes, and renames a category', () async {
    final food = (await database.watchCategories().first).first;
    final id = await database.insertExpense(
      categoryId: food.id,
      amountCents: 1800,
      occurredAt: DateTime(2026, 5, 1, 13),
    );
    await database.updateExpense(
      id: id,
      categoryId: food.id,
      amountCents: 2600,
      occurredAt: DateTime(2026, 5, 2, 13),
    );
    await database.saveCategory(food.copyWith(name: '吃饭', presetCents: 3000));

    final rows = await database.watchExpenses().first;
    expect(rows.single.amountCents, 2600);
    expect(rows.single.category.name, '吃饭');
    expect(rows.single.category.presetCents, 3000);

    await database.deleteExpense(id);
    expect(await database.watchExpenses().first, isEmpty);
  });

  test('rejects a zero amount', () async {
    final food = (await database.watchCategories().first).first;
    expect(
      () => database.insertExpense(
        categoryId: food.id,
        amountCents: 0,
        occurredAt: DateTime(2026, 1, 1),
      ),
      throwsArgumentError,
    );
  });
}
