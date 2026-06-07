import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final controller = ref.read(tripControllerProvider.notifier);
    final summary = state.summaryForMonth(state.focusedDay);
    return AppPage(
      title: state.isWeekView ? '日历总览（周视图）' : '日历总览（月视图）',
      leading: IconButton(
        tooltip: '菜单',
        onPressed: () => context.go('/profile'),
        icon: const Icon(Icons.menu),
      ),
      actions: [
        IconButton(
          tooltip: '筛选',
          onPressed: () => context.go('/stats'),
          icon: const Icon(Icons.filter_alt_outlined),
        ),
        IconButton(
          tooltip: state.isWeekView ? '切换月视图' : '切换周视图',
          onPressed: controller.toggleCalendarMode,
          icon: Icon(state.isWeekView
              ? Icons.calendar_month
              : Icons.view_week_outlined),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoftCard(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: '上个月',
                      onPressed: () => controller.focusMonth(
                        DateTime(state.focusedDay.year,
                            state.focusedDay.month - 1, 1),
                      ),
                      icon: const Icon(Icons.chevron_left,
                          color: AppColors.muted),
                    ),
                    Text(
                      state.isWeekView
                          ? '${monthLabel(state.focusedDay)} 第${_weekOfYear(state.focusedDay)}周'
                          : monthLabel(state.focusedDay),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                    IconButton(
                      tooltip: '下个月',
                      onPressed: () => controller.focusMonth(
                        DateTime(state.focusedDay.year,
                            state.focusedDay.month + 1, 1),
                      ),
                      icon: const Icon(Icons.chevron_right,
                          color: AppColors.muted),
                    ),
                    if (!state.isWeekView) ...[
                      const Spacer(),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final today = dayOnly(DateTime.now());
                          controller.selectDay(today, today);
                        },
                        child: const Text('今',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                TableCalendar<TripRecord>(
                  locale: 'zh_CN',
                  firstDay: DateTime(2020),
                  lastDay: DateTime(2035, 12, 31),
                  focusedDay: state.focusedDay,
                  selectedDayPredicate: (day) =>
                      dateKey(day) == dateKey(state.selectedDay),
                  calendarFormat: state.isWeekView
                      ? CalendarFormat.week
                      : CalendarFormat.month,
                  startingDayOfWeek: StartingDayOfWeek.monday,
                  headerVisible: false,
                  rowHeight: state.isWeekView ? 58 : 72,
                  daysOfWeekHeight: 28,
                  availableGestures: AvailableGestures.horizontalSwipe,
                  eventLoader: (day) {
                    final record = state.recordOn(day);
                    return record == null ? const [] : [record];
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    controller.selectDay(selectedDay, focusedDay);
                  },
                  onPageChanged: controller.focusMonth,
                  daysOfWeekStyle: const DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w800),
                    weekendStyle: TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w800),
                  ),
                  calendarStyle: const CalendarStyle(
                    markersMaxCount: 0,
                    outsideDaysVisible: true,
                  ),
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) =>
                        _CalendarDayCell(day: day),
                    todayBuilder: (context, day, focusedDay) =>
                        _CalendarDayCell(day: day, isToday: true),
                    selectedBuilder: (context, day, focusedDay) =>
                        _CalendarDayCell(day: day, selected: true),
                    outsideBuilder: (context, day, focusedDay) =>
                        _CalendarDayCell(day: day, outside: true),
                  ),
                ),
                const Divider(height: 18),
                const Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    LegendDot(color: AppColors.primary, label: '出差'),
                    LegendDot(color: AppColors.warning, label: '加班'),
                    LegendDot(color: Color(0xFF48C11F), label: '节假日'),
                    LegendDot(color: Color(0xFF59BDEB), label: '项目'),
                    LegendDot(color: AppColors.purple, label: '备注'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (state.isWeekView)
            _WeekRecordList(
              records: state.recordsInWeek(state.selectedDay),
              onOpen: (record) => context.push('/trip/${dateKey(record.date)}'),
            )
          else
            _MonthSummaryCard(summary: summary),
        ],
      ),
    );
  }
}

class _CalendarDayCell extends ConsumerWidget {
  const _CalendarDayCell({
    required this.day,
    this.selected = false,
    this.isToday = false,
    this.outside = false,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final bool outside;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final record = state.recordOn(day);
    final holiday = state.holidayOn(day);
    final weekend =
        day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
    final muted = outside ? AppColors.slate : AppColors.text;
    final dayColor = selected
        ? Colors.white
        : (holiday?.isOfficial == true || weekend ? AppColors.holiday : muted);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: selected ? 34 : null,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              shape: selected ? BoxShape.circle : BoxShape.rectangle,
              border: isToday && !selected
                  ? Border.all(color: AppColors.primary, width: 1.2)
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: TextStyle(
                color: dayColor,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (holiday != null && !outside)
            Text(
              holiday.start.day == day.day ? holiday.name : '休',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color:
                    holiday.isOfficial ? AppColors.holiday : AppColors.success,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            )
          else if (record != null)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              constraints: const BoxConstraints(maxWidth: 50),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                record.city,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            )
          else
            const SizedBox(height: 14),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (record != null) _TinyDot(color: AppColors.primary),
              if (record?.hasOvertime == true) ...[
                const SizedBox(width: 4),
                _TinyDot(color: AppColors.warning),
              ],
              if (holiday != null && !holiday.isOfficial) ...[
                const SizedBox(width: 4),
                const _TinyDot(color: AppColors.success),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TinyDot extends StatelessWidget {
  const _TinyDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _MonthSummaryCard extends StatelessWidget {
  const _MonthSummaryCard({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('本月汇总',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Row(
            children: [
              _SummaryTile(label: '出差天数', value: '${summary.tripDays}天'),
              const SizedBox(width: 10),
              _SummaryTile(
                  label: '差补金额', value: money(summary.allowanceAmount)),
              const SizedBox(width: 10),
              _SummaryTile(label: '加班天数', value: '${summary.overtimeDays}天'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.muted, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekRecordList extends StatelessWidget {
  const _WeekRecordList({
    required this.records,
    required this.onOpen,
  });

  final List<TripRecord> records;
  final ValueChanged<TripRecord> onOpen;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.all(18),
              child: Text('本周暂无出差记录', style: TextStyle(color: AppColors.muted)),
            )
          else
            for (final record in records)
              _WeekRecordTile(record: record, onTap: () => onOpen(record)),
          const SizedBox(height: 8),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 20,
            runSpacing: 10,
            children: [
              LegendDot(color: AppColors.warning, label: '出差中'),
              LegendDot(color: AppColors.primary, label: '进行中'),
              LegendDot(color: AppColors.slate, label: '未开始'),
              LegendDot(color: AppColors.success, label: '已结束'),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekRecordTile extends StatelessWidget {
  const _WeekRecordTile({
    required this.record,
    required this.onTap,
  });

  final TripRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = colorForStatus(record.status);
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${monthDayLabel(record.date)} ${weekdayLabel(record.date)}',
                        style: TextStyle(
                          color: record.status == TripStatus.active
                              ? AppColors.primary
                              : AppColors.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      '${money(record.allowanceRate)}/天',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Text(record.city,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 10),
                    StatusBadge(
                        label: record.project, color: AppColors.primary),
                    const Spacer(),
                    Text('差补：${money(record.allowanceAmount)}',
                        style: const TextStyle(color: AppColors.muted)),
                  ],
                ),
                const SizedBox(height: 9),
                StatusBadge(label: record.status.label, color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

int _weekOfYear(DateTime date) {
  final firstDay = DateTime(date.year, 1, 1);
  final dayOfYear = date.difference(firstDay).inDays + 1;
  return ((dayOfYear + firstDay.weekday - 1) / 7).ceil();
}
