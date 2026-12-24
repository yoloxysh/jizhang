import 'package:material_ui/material_ui.dart';

import '../logic/amount_editor.dart';
import '../logic/date_ranges.dart';
import '../models.dart';
import '../theme.dart';
import 'amount_pad.dart';
import 'category_avatar.dart';

Future<SheetOutcome?> showExpenseSheet({
  required BuildContext context,
  required List<CategoryItem> categories,
  CategoryItem? selected,
  ExpenseItem? editing,
}) {
  if (categories.isEmpty) return Future.value();
  return showModalBottomSheet<SheetOutcome>(
    context: context,
    isScrollControlled: true,
    backgroundColor: LedgerColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return ExpenseSheet(
        categories: categories,
        selected: selected ?? editing?.category ?? categories.first,
        editing: editing,
      );
    },
  );
}

class _LiveAmount extends StatelessWidget {
  const _LiveAmount(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      '¥$text',
      style: const TextStyle(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        height: 1.05,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}

class ExpenseSheet extends StatefulWidget {
  const ExpenseSheet({
    super.key,
    required this.categories,
    required this.selected,
    this.editing,
  });

  final List<CategoryItem> categories;
  final CategoryItem selected;
  final ExpenseItem? editing;

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  late CategoryItem _category = widget.selected;
  late DateTime _occurred = widget.editing?.occurredAt ?? DateTime.now();
  late final AmountEditor _editor = AmountEditor(
    widget.editing?.amountCents ?? widget.selected.presetCents,
  );
  late var _touched = widget.editing != null;

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _occurred,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurred),
    );
    if (!mounted) return;
    setState(() {
      _occurred = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _occurred.hour,
        time?.minute ?? _occurred.minute,
      );
    });
  }

  void _select(CategoryItem category) {
    setState(() {
      _category = category;
      if (!_touched) {
        _editor
          ..text = AmountEditor.plainCents(category.presetCents)
          ..overwrite = true;
      }
    });
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('删除这笔？'),
          content: const Text('这笔记账会从账本里去掉。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      Navigator.pop(context, const SheetOutcome.delete());
    }
  }

  void _save() {
    if (_editor.cents <= 0) return;
    Navigator.pop(
      context,
      SheetOutcome.save(
        ExpenseDraft(
          categoryId: _category.id,
          amountCents: _editor.cents,
          occurredAt: _occurred,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing != null;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 6, 20, 12 + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: SizedBox(
                width: 36,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: LedgerColors.line,
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              editing ? '修改这笔' : '记一笔',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_rounded, size: 18),
                label: Text(formatStamp(_occurred, DateTime.now())),
              ),
            ),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final category = widget.categories[index];
                  final selected = category.id == _category.id;
                  return InkWell(
                    onTap: () => _select(category),
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 64,
                      child: Column(
                        children: [
                          CategoryAvatar(
                            iconKey: category.iconKey,
                            colorValue: category.colorValue,
                            selected: selected,
                            size: 48,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? LedgerColors.ink
                                  : LedgerColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Center(child: _LiveAmount(_editor.display)),
            if (!_touched)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '预设价格，点数字重新输入',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: LedgerColors.muted, fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            AmountPad(
              editor: _editor,
              onChanged: () => setState(() => _touched = true),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _editor.cents > 0 ? _save : null,
              child: Text(editing ? '保存' : '记下'),
            ),
            if (editing)
              TextButton(
                onPressed: _delete,
                child: const Text(
                  '删除这笔',
                  style: TextStyle(color: LedgerColors.danger),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
