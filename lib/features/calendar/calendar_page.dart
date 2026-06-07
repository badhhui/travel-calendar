import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import 'trip_edit_sheet.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final controller = ref.read(tripControllerProvider.notifier);
    final summary = state.summaryForMonth(state.focusedDay);
    return AppPage(
      title: '',
      showAppBar: false,
      scrollable: false,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MonthSummaryCard(summary: summary),
          const SizedBox(height: 10),
          Expanded(
            child: SoftCard(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final rowHeight =
                      ((constraints.maxHeight - 98) / 6).clamp(48.0, 64.0);
                  return Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: '上个月',
                            onPressed: () => controller.focusMonth(
                              DateTime(
                                state.focusedDay.year,
                                state.focusedDay.month - 1,
                                1,
                              ),
                            ),
                            icon: const Icon(
                              Icons.chevron_left,
                              color: AppColors.muted,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                monthLabel(state.focusedDay),
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: '下个月',
                            onPressed: () => controller.focusMonth(
                              DateTime(
                                state.focusedDay.year,
                                state.focusedDay.month + 1,
                                1,
                              ),
                            ),
                            icon: const Icon(
                              Icons.chevron_right,
                              color: AppColors.muted,
                            ),
                          ),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              final today = dayOnly(DateTime.now());
                              controller.selectDay(today, today);
                            },
                            child: const Text(
                              '今',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      TableCalendar<TripRecord>(
                        locale: 'zh_CN',
                        firstDay: DateTime(2020),
                        lastDay: DateTime(2035, 12, 31),
                        focusedDay: state.focusedDay,
                        selectedDayPredicate: (day) =>
                            dateKey(day) == dateKey(state.selectedDay),
                        calendarFormat: CalendarFormat.month,
                        startingDayOfWeek: StartingDayOfWeek.monday,
                        headerVisible: false,
                        rowHeight: rowHeight,
                        daysOfWeekHeight: 24,
                        availableGestures: AvailableGestures.horizontalSwipe,
                        eventLoader: (day) {
                          final record = state.recordOn(day);
                          return record == null ? const [] : [record];
                        },
                        onDaySelected: (selectedDay, focusedDay) {
                          if (selectedDay.month != state.focusedDay.month ||
                              selectedDay.year != state.focusedDay.year) {
                            return;
                          }
                          controller.selectDay(selectedDay, focusedDay);
                        },
                        onPageChanged: controller.focusMonth,
                        daysOfWeekStyle: const DaysOfWeekStyle(
                          weekdayStyle: TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w800,
                          ),
                          weekendStyle: TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        calendarStyle: const CalendarStyle(
                          markersMaxCount: 0,
                          outsideDaysVisible: false,
                        ),
                        calendarBuilders: CalendarBuilders(
                          defaultBuilder: (context, day, focusedDay) =>
                              _CalendarDayCell(day: day),
                          todayBuilder: (context, day, focusedDay) =>
                              _CalendarDayCell(day: day, isToday: true),
                          selectedBuilder: (context, day, focusedDay) =>
                              _CalendarDayCell(day: day, selected: true),
                          outsideBuilder: (context, day, focusedDay) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                      const Spacer(),
                      const Divider(height: 10),
                      const Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          LegendDot(color: AppColors.primary, label: '出差'),
                          LegendDot(color: Color(0xFF48C11F), label: '节假日'),
                          LegendDot(color: Color(0xFF59BDEB), label: '项目'),
                          LegendDot(color: AppColors.purple, label: '备注'),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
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
  });

  final DateTime day;
  final bool selected;
  final bool isToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final record = state.recordOn(day);
    final holiday = state.holidayOn(day);
    final dayColor = selected ? Colors.white : AppColors.text;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: () => showTripEditSheet(
        context,
        date: day,
        record: record,
      ),
      child: Padding(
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
            if (holiday != null)
              Text(
                holiday.start.day == day.day ? holiday.name : '休',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color:
                      holiday.isOfficial ? AppColors.muted : AppColors.success,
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
                if (record != null) const _TinyDot(color: AppColors.primary),
                if (holiday != null && !holiday.isOfficial) ...[
                  const SizedBox(width: 4),
                  const _TinyDot(color: AppColors.success),
                ],
              ],
            ),
          ],
        ),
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
          const Text(
            '本月汇总',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _SummaryTile(label: '出差天数', value: '${summary.tripDays}天'),
              const SizedBox(width: 10),
              _SummaryTile(
                label: '差补金额',
                value: money(summary.allowanceAmount),
              ),
              const SizedBox(width: 10),
              _SummaryTile(label: '覆盖城市', value: '${summary.cityCount}个'),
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
            Text(
              label,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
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
