import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../logic/amount_editor.dart';
import '../logic/date_ranges.dart';
import '../logic/report_math.dart';
import '../models.dart';
import '../theme.dart';
import 'amount_sheet.dart';
import 'category_avatar.dart';
import 'db_watch.dart';
import 'money_text.dart';

class LedgerPage extends StatelessWidget {
  const LedgerPage({super.key});

  Future<void> _edit(BuildContext context, ExpenseItem item) async {
    final database = AppScope.of(context);
    final categories = await database.watchCategories().first;
    if (!context.mounted) return;
    final outcome = await showExpenseSheet(
      context: context,
      categories: categories,
      editing: item,
    );
    if (outcome == null || !context.mounted) return;
    if (outcome.delete) {
      await database.deleteExpense(item.id);
      return;
    }
    final draft = outcome.draft!;
    await database.updateExpense(
      id: item.id,
      categoryId: draft.categoryId,
      amountCents: draft.amountCents,
      occurredAt: draft.occurredAt,
    );
  }

  Future<void> _delete(BuildContext context, ExpenseItem item) async {
    final database = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await database.deleteExpense(item.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text('已删除${item.category.name}'),
        action: SnackBarAction(
          label: '撤销',
          onPressed: () {
            database.insertExpense(
              categoryId: item.categoryId,
              amountCents: item.amountCents,
              occurredAt: item.occurredAt,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DbWatch<List<ExpenseItem>>(
      seed: const [],
      streamFor: (database) => database.watchExpenses(),
      builder: (context, expenses) {
        final groups = groupByDay(expenses);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Text(
                '流水',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: groups.isEmpty
                  ? const _EmptyLedger()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: groups.length,
                      itemBuilder: (context, index) {
                        return _DayCard(
                          group: groups[index],
                          now: DateTime.now(),
                          onTap: (item) => _edit(context, item),
                          onDismiss: (item) => _delete(context, item),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyLedger extends StatelessWidget {
  const _EmptyLedger();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Text(
        '还没有记账。回到首页，轻点或长按中间的按钮记下第一笔。',
        style: TextStyle(color: LedgerColors.muted, height: 1.5),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.group,
    required this.now,
    required this.onTap,
    required this.onDismiss,
  });

  final DayGroup group;
  final DateTime now;
  final ValueChanged<ExpenseItem> onTap;
  final ValueChanged<ExpenseItem> onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: LedgerColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    dayHeading(group.day, now),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                MoneyText(group.totalCents, size: 16),
              ],
            ),
          ),
          for (final item in group.items)
            Dismissible(
              key: ValueKey(item.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => onDismiss(item),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                color: LedgerColors.danger,
                child: const Icon(Icons.delete_outline, color: Colors.white),
              ),
              child: ListTile(
                onTap: () => onTap(item),
                leading: CategoryAvatar(
                  iconKey: item.category.iconKey,
                  colorValue: item.category.colorValue,
                ),
                title: Text(item.category.name),
                subtitle: Text(formatClock(item.occurredAt)),
                trailing: Text(
                  '¥${yuanLabel(item.amountCents)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
