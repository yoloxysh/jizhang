import 'package:material_ui/material_ui.dart';

import '../logic/amount_editor.dart';
import '../logic/date_ranges.dart';
import '../logic/report_math.dart';
import '../models.dart';
import '../theme.dart';
import 'category_avatar.dart';
import 'db_watch.dart';
import 'money_text.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  ReportPeriod _period = ReportPeriod.day;
  DateTime _anchor = DateTime.now();
  late DateTime _customStart = startOfMonth(DateTime.now());
  late DateTime _customEnd = startOfDay(DateTime.now());

  DateRange get _range => rangeFor(
    period: _period,
    anchor: _anchor,
    customStart: _customStart,
    customEnd: _customEnd,
  );

  Future<void> _pickCustom(bool start) async {
    final initial = start ? _customStart : _customEnd;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _customStart = startOfDay(picked);
      } else {
        _customEnd = startOfDay(picked);
      }
      final range = customRange(_customStart, _customEnd);
      _customStart = startOfDay(range.start);
      _customEnd = startOfDay(range.end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final range = _range;
    final labels = reportLabels(
      period: _period,
      anchor: _anchor,
      now: now,
      range: range,
    );
    final replay =
        '${_period.name}-${range.start.millisecondsSinceEpoch}-${range.end.millisecondsSinceEpoch}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Text(
            '报表',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: DbWatch<List<ExpenseItem>>(
            seed: const [],
            replayKey: replay,
            streamFor: (database) =>
                database.watchExpenses(start: range.start, end: range.end),
            builder: (context, expenses) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  _PeriodSwitcher(
                    period: _period,
                    onChanged: (period) => setState(() => _period = period),
                  ),
                  const SizedBox(height: 12),
                  if (_period == ReportPeriod.custom)
                    _CustomRange(
                      start: _customStart,
                      end: _customEnd,
                      onStart: () => _pickCustom(true),
                      onEnd: () => _pickCustom(false),
                    )
                  else
                    _RangeNav(
                      title: labels.title,
                      subtitle: labels.subtitle,
                      canNext: canMoveNext(_period, _anchor, now),
                      onPrevious: () => setState(
                        () => _anchor = shiftAnchor(_period, _anchor, -1),
                      ),
                      onNext: () => setState(
                        () => _anchor = shiftAnchor(_period, _anchor, 1),
                      ),
                    ),
                  const SizedBox(height: 16),
                  ReportSummary(expenses: expenses, title: labels.title),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class ReportSummary extends StatelessWidget {
  const ReportSummary({super.key, required this.expenses, required this.title});

  final List<ExpenseItem> expenses;
  final String title;

  @override
  Widget build(BuildContext context) {
    final total = totalCents(expenses);
    final sums = summarize(expenses);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: LedgerColors.greenDark,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Color(0xFFD7E8E1), fontSize: 13),
              ),
              const SizedBox(height: 6),
              MoneyText(total, size: 36, color: Colors.white),
              const SizedBox(height: 6),
              Text(
                expenses.isEmpty ? '没有支出' : '共 ${expenses.length} 笔',
                style: const TextStyle(color: Color(0xFFD7E8E1)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (sums.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Text(
              '这段时间没有支出',
              textAlign: TextAlign.center,
              style: TextStyle(color: LedgerColors.muted),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            decoration: BoxDecoration(
              color: LedgerColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                for (final sum in sums) _CategoryBar(sum: sum, total: total),
              ],
            ),
          ),
        if (expenses.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text('明细', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final item in expenses)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CategoryAvatar(
                iconKey: item.category.iconKey,
                colorValue: item.category.colorValue,
                size: 40,
              ),
              title: Text(item.category.name),
              subtitle: Text(formatStamp(item.occurredAt, DateTime.now())),
              trailing: Text(
                '¥${yuanLabel(item.amountCents)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.sum, required this.total});

  final CategorySum sum;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : sum.cents / total;
    final color = Color(sum.category.colorValue);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CategoryAvatar(
            iconKey: sum.category.iconKey,
            colorValue: sum.category.colorValue,
            size: 36,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(sum.category.name)),
                    Text(
                      shareLabel(sum.cents, total),
                      style: const TextStyle(
                        color: LedgerColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '¥${yuanLabel(sum.cents)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 6,
                    color: color,
                    backgroundColor: LedgerColors.line,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodSwitcher extends StatelessWidget {
  const _PeriodSwitcher({required this.period, required this.onChanged});

  final ReportPeriod period;
  final ValueChanged<ReportPeriod> onChanged;

  static const _labels = ['日报', '周报', '月报', '自定义'];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LedgerColors.line.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (var index = 0; index < ReportPeriod.values.length; index++)
              Expanded(
                child: _PeriodCell(
                  label: _labels[index],
                  selected: ReportPeriod.values[index] == period,
                  onTap: () => onChanged(ReportPeriod.values[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PeriodCell extends StatelessWidget {
  const _PeriodCell({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? LedgerColors.card : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 36,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? LedgerColors.ink : LedgerColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RangeNav extends StatelessWidget {
  const _RangeNav({
    required this.title,
    required this.subtitle,
    required this.canNext,
    required this.onPrevious,
    required this.onNext,
  });

  final String title;
  final String subtitle;
  final bool canNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: '上一段',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: LedgerColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: '下一段',
          onPressed: canNext ? onNext : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _CustomRange extends StatelessWidget {
  const _CustomRange({
    required this.start,
    required this.end,
    required this.onStart,
    required this.onEnd,
  });

  final DateTime start;
  final DateTime end;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    String label(DateTime date) => '${date.year}年${date.month}月${date.day}日';
    return Row(
      children: [
        Expanded(
          child: _DateButton(title: '开始', value: label(start), onTap: onStart),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text('至', style: TextStyle(color: LedgerColors.muted)),
        ),
        Expanded(
          child: _DateButton(title: '结束', value: label(end), onTap: onEnd),
        ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LedgerColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: LedgerColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
