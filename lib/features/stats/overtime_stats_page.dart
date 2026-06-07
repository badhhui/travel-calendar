import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/stat_charts.dart';

class OvertimeStatsPage extends ConsumerWidget {
  const OvertimeStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final month = state.focusedDay;
    final summary = state.summaryForMonth(month);
    final records = state.overtimeRecords(month);
    return AppPage(
      title: '加班统计',
      leading: IconButton(
        tooltip: '返回',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.chevron_left),
      ),
      child: Column(
        children: [
          MonthButton(
            month: month,
            onTap: () => _pickMonth(context, ref, month),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  icon: Icons.access_time,
                  label: '加班天数',
                  value: '${summary.overtimeDays}',
                  suffix: '天',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: MetricCard(
                  icon: Icons.timer,
                  label: '加班时长',
                  value: summary.overtimeHours.toStringAsFixed(1),
                  suffix: '小时',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text('加班趋势（小时）',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                    ),
                    Text('单位：小时',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 205,
                  child: OvertimeBarChart(records: records),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('加班明细',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                if (records.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(18),
                    child: Center(
                      child: Text('暂无加班记录',
                          style: TextStyle(color: AppColors.muted)),
                    ),
                  )
                else
                  for (final record in records)
                    _OvertimeLine(
                      record: record,
                      onTap: () =>
                          context.push('/trip/${dateKey(record.date)}'),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickMonth(
      BuildContext context, WidgetRef ref, DateTime month) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: month,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      ref
          .read(tripControllerProvider.notifier)
          .focusMonth(DateTime(picked.year, picked.month, 1));
    }
  }
}

class _OvertimeLine extends StatelessWidget {
  const _OvertimeLine({required this.record, required this.onTap});

  final TripRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  child: Text(
                    monthDayLabel(record.date),
                    style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w800),
                  ),
                ),
                SizedBox(
                  width: 58,
                  child: Text(
                    weekdayLabel(record.date),
                    style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: Text(record.project,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800)),
                ),
                Text(
                  '${record.overtimeHours.toStringAsFixed(1)}h',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}
