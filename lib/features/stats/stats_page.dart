import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/stat_charts.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final month = state.focusedDay;
    final summary = state.summaryForMonth(month);
    final cityItems = state.distributionByCity(month);
    return AppPage(
      title: '统计总览',
      leading: IconButton(
        tooltip: '返回日历',
        onPressed: () => context.go('/calendar'),
        icon: const Icon(Icons.chevron_left),
      ),
      actions: [
        IconButton(
          tooltip: '筛选',
          onPressed: () => _showStatMenu(context),
          icon: const Icon(Icons.filter_alt_outlined, color: AppColors.primary),
        ),
      ],
      child: Column(
        children: [
          MonthButton(
              month: month, onTap: () => _pickMonth(context, ref, month)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.9,
            children: [
              MetricCard(
                  icon: Icons.calendar_month,
                  label: '出差天数',
                  value: '${summary.tripDays}',
                  suffix: '天'),
              MetricCard(
                  icon: Icons.account_balance_wallet,
                  label: '差补金额',
                  value: money(summary.allowanceAmount)),
              MetricCard(
                  icon: Icons.access_time,
                  label: '加班天数',
                  value: '${summary.overtimeDays}',
                  suffix: '天'),
              MetricCard(
                  icon: Icons.apartment,
                  label: '覆盖城市',
                  value: '${summary.cityCount}',
                  suffix: '个'),
            ],
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            onTap: () => context.push('/stats/project'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        '月度趋势（差补金额）',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text('单位：元',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 205,
                  child:
                      TrendLineChart(values: state.dailyAllowanceTrend(month)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(14),
            onTap: () => context.push('/stats/city'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('城市分布',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      width: 150,
                      height: 128,
                      child: DistributionDonutChart(items: cityItems),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          for (var index = 0;
                              index < cityItems.take(4).length;
                              index++)
                            _LegendLine(
                              color: DistributionDonutChart.colors[index],
                              item: cityItems[index],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: '城市统计',
                  icon: Icons.location_city,
                  onPressed: () => context.push('/stats/city'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: '加班统计',
                  icon: Icons.schedule,
                  onPressed: () => context.push('/stats/overtime'),
                ),
              ),
            ],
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

  void _showStatMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.location_city),
              title: const Text('城市统计'),
              onTap: () {
                Navigator.of(context).pop();
                context.push('/stats/city');
              },
            ),
            ListTile(
              leading: const Icon(Icons.work_outline),
              title: const Text('项目统计'),
              onTap: () {
                Navigator.of(context).pop();
                context.push('/stats/project');
              },
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('加班统计'),
              onTap: () {
                Navigator.of(context).pop();
                context.push('/stats/overtime');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendLine extends StatelessWidget {
  const _LegendLine({
    required this.color,
    required this.item,
  });

  final Color color;
  final DistributionItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 10,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(item.name,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          ),
          Text('${item.days}天',
              style: const TextStyle(color: AppColors.muted, fontSize: 14)),
          const SizedBox(width: 16),
          Text(money(item.amount),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
