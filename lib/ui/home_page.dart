import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../logic/amount_editor.dart';
import '../logic/date_ranges.dart';
import '../logic/report_math.dart';
import '../models.dart';
import '../theme.dart';
import 'amount_sheet.dart';
import 'category_page.dart';
import 'db_watch.dart';
import 'money_text.dart';
import 'radial_pad.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  DateTime _today = DateTime.now();
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _armMidnight();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _rollDay();
  }

  void _armMidnight() {
    _midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(next.difference(now) + const Duration(seconds: 1), () {
      _rollDay();
      _armMidnight();
    });
  }

  void _rollDay() {
    final now = DateTime.now();
    if (!mounted || isSameDay(now, _today)) return;
    setState(() => _today = now);
  }

  Future<void> _record(
    List<CategoryItem> categories, {
    CategoryItem? selected,
  }) async {
    if (categories.isEmpty) {
      _toast('还没有分类');
      return;
    }
    final outcome = await showExpenseSheet(
      context: context,
      categories: categories,
      selected: selected ?? categories.first,
    );
    if (outcome?.draft == null || !mounted) return;
    final draft = outcome!.draft!;
    try {
      await AppScope.of(context).insertExpense(
        categoryId: draft.categoryId,
        amountCents: draft.amountCents,
        occurredAt: draft.occurredAt,
      );
    } on Object {
      if (mounted) _toast('没有记下，请再试一次');
      return;
    }
    if (!mounted) return;
    final name = categories
        .firstWhere((item) => item.id == draft.categoryId)
        .name;
    _toast('已记下 $name ¥${yuanLabel(draft.amountCents)}');
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final range = dayRange(_today);
    final replay =
        '${range.start.year}-${range.start.month}-${range.start.day}';
    return DbWatch<List<CategoryItem>>(
      seed: const [],
      streamFor: (database) => database.watchCategories(),
      builder: (context, categories) {
        return DbWatch<List<ExpenseItem>>(
          seed: const [],
          replayKey: replay,
          streamFor: (database) =>
              database.watchExpenses(start: range.start, end: range.end),
          builder: (context, expenses) {
            return Column(
              children: [
                _HomeHeader(
                  total: totalCents(expenses),
                  count: expenses.length,
                  onCategories: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const CategoryPage(),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: RadialPad(
                    categories: categories,
                    onTap: () => _record(categories),
                    onSelected: (category) =>
                        _record(categories, selected: category),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 18),
                  child: Text(
                    '轻点记账，长按后拖到分类',
                    style: TextStyle(color: LedgerColors.muted, fontSize: 13),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.total,
    required this.count,
    required this.onCategories,
  });

  final int total;
  final int count;
  final VoidCallback onCategories;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '今日支出',
                  style: TextStyle(color: LedgerColors.muted, fontSize: 14),
                ),
                const SizedBox(height: 4),
                MoneyText(total, size: 40),
                const SizedBox(height: 6),
                Text(
                  count == 0 ? '今天还没有支出' : '共 $count 笔',
                  style: const TextStyle(
                    color: LedgerColors.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '分类',
            onPressed: onCategories,
            icon: const Icon(Icons.grid_view_rounded),
          ),
        ],
      ),
    );
  }
}
