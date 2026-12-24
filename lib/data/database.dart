import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../logic/amount_editor.dart';
import '../models.dart';

part 'database.g.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get iconKey => text()();
  IntColumn get colorValue => integer()();
  IntColumn get presetCents => integer()();
  IntColumn get sortOrder => integer()();
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get amountCents => integer()();
  DateTimeColumn get occurredAt => dateTime()();
}

@DriftDatabase(tables: [Categories, Expenses])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'jizhang'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await batch((batch) {
        batch.insertAll(categories, _seed);
      });
    },
  );

  Stream<List<CategoryItem>> watchCategories() {
    final query = select(categories)
      ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]);
    return query.watch().map(
      (rows) => [for (final row in rows) _category(row)],
    );
  }

  Stream<List<ExpenseItem>> watchExpenses({DateTime? start, DateTime? end}) {
    final query = select(expenses).join([
      innerJoin(categories, categories.id.equalsExp(expenses.categoryId)),
    ]);
    if (start != null && end != null) {
      query.where(expenses.occurredAt.isBetweenValues(start, end));
    } else if (start != null) {
      query.where(expenses.occurredAt.isBiggerOrEqualValue(start));
    } else if (end != null) {
      query.where(expenses.occurredAt.isSmallerOrEqualValue(end));
    }
    query.orderBy([
      OrderingTerm(expression: expenses.occurredAt, mode: OrderingMode.desc),
      OrderingTerm(expression: expenses.id, mode: OrderingMode.desc),
    ]);
    return query.watch().map((rows) => [for (final row in rows) _expense(row)]);
  }

  Future<int> insertExpense({
    required int categoryId,
    required int amountCents,
    required DateTime occurredAt,
  }) {
    _checkAmount(amountCents);
    return into(expenses).insert(
      ExpensesCompanion.insert(
        categoryId: categoryId,
        amountCents: amountCents,
        occurredAt: occurredAt,
      ),
    );
  }

  Future<void> updateExpense({
    required int id,
    required int categoryId,
    required int amountCents,
    required DateTime occurredAt,
  }) {
    _checkAmount(amountCents);
    return (update(expenses)..where((row) => row.id.equals(id))).write(
      ExpensesCompanion(
        categoryId: Value(categoryId),
        amountCents: Value(amountCents),
        occurredAt: Value(occurredAt),
      ),
    );
  }

  Future<void> deleteExpense(int id) {
    return (delete(expenses)..where((row) => row.id.equals(id))).go();
  }

  Future<void> saveCategory(CategoryItem item) {
    final name = item.name.trim();
    if (name.isEmpty || name.length > 6) {
      throw ArgumentError.value(item.name, 'name');
    }
    if (item.presetCents < 0 || item.presetCents > kMaxCents) {
      throw ArgumentError.value(item.presetCents, 'presetCents');
    }
    return (update(categories)..where((row) => row.id.equals(item.id))).write(
      CategoriesCompanion(
        name: Value(name),
        iconKey: Value(item.iconKey),
        colorValue: Value(item.colorValue),
        presetCents: Value(item.presetCents),
      ),
    );
  }

  CategoryItem _category(Category row) {
    return CategoryItem(
      id: row.id,
      name: row.name,
      iconKey: row.iconKey,
      colorValue: row.colorValue,
      presetCents: row.presetCents,
      sortOrder: row.sortOrder,
    );
  }

  ExpenseItem _expense(TypedResult row) {
    final expense = row.readTable(expenses);
    return ExpenseItem(
      id: expense.id,
      categoryId: expense.categoryId,
      amountCents: expense.amountCents,
      occurredAt: expense.occurredAt,
      category: _category(row.readTable(categories)),
    );
  }

  void _checkAmount(int amountCents) {
    if (amountCents <= 0 || amountCents > kMaxCents) {
      throw ArgumentError.value(amountCents, 'amountCents');
    }
  }
}

final _seed = <CategoriesCompanion>[
  CategoriesCompanion.insert(
    name: '餐饮',
    iconKey: 'restaurant',
    colorValue: 0xFFE07A3D,
    presetCents: 2800,
    sortOrder: 0,
  ),
  CategoriesCompanion.insert(
    name: '通勤',
    iconKey: 'commute',
    colorValue: 0xFF3D7CC9,
    presetCents: 400,
    sortOrder: 1,
  ),
  CategoriesCompanion.insert(
    name: '烟酒',
    iconKey: 'liquor',
    colorValue: 0xFF8C4A3A,
    presetCents: 2000,
    sortOrder: 2,
  ),
  CategoriesCompanion.insert(
    name: '购物',
    iconKey: 'shopping',
    colorValue: 0xFFC45C86,
    presetCents: 5000,
    sortOrder: 3,
  ),
  CategoriesCompanion.insert(
    name: '日用',
    iconKey: 'daily',
    colorValue: 0xFF2F8F78,
    presetCents: 1500,
    sortOrder: 4,
  ),
  CategoriesCompanion.insert(
    name: '娱乐',
    iconKey: 'fun',
    colorValue: 0xFF6C5CE7,
    presetCents: 3000,
    sortOrder: 5,
  ),
  CategoriesCompanion.insert(
    name: '医疗',
    iconKey: 'medical',
    colorValue: 0xFFD1544A,
    presetCents: 2000,
    sortOrder: 6,
  ),
  CategoriesCompanion.insert(
    name: '其他',
    iconKey: 'other',
    colorValue: 0xFF7A736A,
    presetCents: 1000,
    sortOrder: 7,
  ),
];
