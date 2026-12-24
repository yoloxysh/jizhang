class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.presetCents,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final String iconKey;
  final int colorValue;
  final int presetCents;
  final int sortOrder;

  CategoryItem copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    int? presetCents,
  }) {
    return CategoryItem(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      presetCents: presetCents ?? this.presetCents,
      sortOrder: sortOrder,
    );
  }
}

class ExpenseItem {
  const ExpenseItem({
    required this.id,
    required this.categoryId,
    required this.amountCents,
    required this.occurredAt,
    required this.category,
  });

  final int id;
  final int categoryId;
  final int amountCents;
  final DateTime occurredAt;
  final CategoryItem category;
}

class ExpenseDraft {
  const ExpenseDraft({
    required this.categoryId,
    required this.amountCents,
    required this.occurredAt,
  });

  final int categoryId;
  final int amountCents;
  final DateTime occurredAt;
}

class SheetOutcome {
  const SheetOutcome.save(this.draft) : delete = false;
  const SheetOutcome.delete() : delete = true, draft = null;

  final bool delete;
  final ExpenseDraft? draft;
}
