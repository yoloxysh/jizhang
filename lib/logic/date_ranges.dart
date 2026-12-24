enum ReportPeriod { day, week, month, custom }

class DateRange {
  const DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime time) => !time.isBefore(start) && !time.isAfter(end);
}

class ReportLabels {
  const ReportLabels(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime endOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateRange dayRange(DateTime date) =>
    DateRange(startOfDay(date), endOfDay(date));

DateTime startOfWeek(DateTime date) {
  final day = startOfDay(date);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

DateRange weekRange(DateTime date) {
  final start = startOfWeek(date);
  return DateRange(start, endOfDay(start.add(const Duration(days: 6))));
}

DateTime startOfMonth(DateTime date) => DateTime(date.year, date.month, 1);

DateRange monthRange(DateTime date) {
  final start = startOfMonth(date);
  final last = DateTime(date.year, date.month + 1, 0);
  return DateRange(start, endOfDay(last));
}

DateRange customRange(DateTime start, DateTime end) {
  final a = startOfDay(start);
  final b = startOfDay(end);
  if (a.isAfter(b)) return DateRange(b, endOfDay(a));
  return DateRange(a, endOfDay(b));
}

DateRange rangeFor({
  required ReportPeriod period,
  required DateTime anchor,
  required DateTime customStart,
  required DateTime customEnd,
}) {
  return switch (period) {
    ReportPeriod.day => dayRange(anchor),
    ReportPeriod.week => weekRange(anchor),
    ReportPeriod.month => monthRange(anchor),
    ReportPeriod.custom => customRange(customStart, customEnd),
  };
}

DateTime shiftAnchor(ReportPeriod period, DateTime anchor, int direction) {
  return switch (period) {
    ReportPeriod.day => anchor.add(Duration(days: direction)),
    ReportPeriod.week => anchor.add(Duration(days: 7 * direction)),
    ReportPeriod.month => DateTime(anchor.year, anchor.month + direction, 1),
    ReportPeriod.custom => anchor,
  };
}

bool canMoveNext(ReportPeriod period, DateTime anchor, DateTime now) {
  return switch (period) {
    ReportPeriod.day => startOfDay(anchor).isBefore(startOfDay(now)),
    ReportPeriod.week => startOfWeek(anchor).isBefore(startOfWeek(now)),
    ReportPeriod.month => DateTime(
      anchor.year,
      anchor.month,
    ).isBefore(DateTime(now.year, now.month)),
    ReportPeriod.custom => false,
  };
}

const _weekdayMarks = ['一', '二', '三', '四', '五', '六', '日'];

String weekdayLabel(DateTime date) => '周${_weekdayMarks[date.weekday - 1]}';

String dayHeading(DateTime day, DateTime now) {
  final today = startOfDay(now);
  final date = startOfDay(day);
  final week = weekdayLabel(date);
  if (isSameDay(date, today)) return '今天 $week';
  if (isSameDay(date, today.subtract(const Duration(days: 1)))) {
    return '昨天 $week';
  }
  return '${date.month}月${date.day}日 $week';
}

String formatClock(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String formatStamp(DateTime time, DateTime now) {
  final today = startOfDay(now);
  final day = startOfDay(time);
  final clock = formatClock(time);
  if (isSameDay(day, today)) return '今天 $clock';
  if (isSameDay(day, today.subtract(const Duration(days: 1)))) {
    return '昨天 $clock';
  }
  return '${time.month}月${time.day}日 $clock';
}

String spanLabel(DateRange range) {
  String one(DateTime date) => '${date.month}月${date.day}日';
  if (isSameDay(range.start, range.end)) {
    return '${one(range.start)} ${weekdayLabel(range.start)}';
  }
  return '${one(range.start)} – ${one(range.end)}';
}

ReportLabels reportLabels({
  required ReportPeriod period,
  required DateTime anchor,
  required DateTime now,
  required DateRange range,
}) {
  return switch (period) {
    ReportPeriod.day => ReportLabels(_dayTitle(anchor, now), spanLabel(range)),
    ReportPeriod.week => ReportLabels(
      _weekTitle(anchor, now),
      spanLabel(range),
    ),
    ReportPeriod.month => ReportLabels(
      _monthTitle(anchor, now),
      spanLabel(range),
    ),
    ReportPeriod.custom => ReportLabels('自定义', spanLabel(range)),
  };
}

String _dayTitle(DateTime anchor, DateTime now) {
  final day = startOfDay(anchor);
  final today = startOfDay(now);
  if (isSameDay(day, today)) return '今天';
  if (isSameDay(day, today.subtract(const Duration(days: 1)))) return '昨天';
  return '${day.month}月${day.day}日';
}

String _weekTitle(DateTime anchor, DateTime now) {
  final start = startOfWeek(anchor);
  if (isSameDay(start, startOfWeek(now))) return '本周';
  if (isSameDay(start, startOfWeek(now.subtract(const Duration(days: 7))))) {
    return '上周';
  }
  return '周报';
}

String _monthTitle(DateTime anchor, DateTime now) {
  if (anchor.year == now.year && anchor.month == now.month) return '本月';
  if (anchor.year == now.year) return '${anchor.month}月';
  return '${anchor.year}年${anchor.month}月';
}
