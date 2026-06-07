import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    final year = state.focusedDay.year;
    final summary = state.summaryForYear(year);
    final cityItems = state.distributionByCityYear(year);
    final projectItems = state.distributionByProjectYear(year);
    return AppPage(
      title: '年度统计',
      actions: [
        TextButton.icon(
          onPressed: () => _pickYear(context, ref, year),
          icon: const Icon(Icons.keyboard_arrow_down),
          label: Text(
            '$year年',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
      ],
      child: Column(
        children: [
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
                suffix: '天',
              ),
              MetricCard(
                icon: Icons.account_balance_wallet,
                label: '差补金额',
                value: money(summary.allowanceAmount),
              ),
              MetricCard(
                icon: Icons.work,
                label: '参加项目',
                value: '${summary.projectCount}',
                suffix: '个',
              ),
              MetricCard(
                icon: Icons.apartment,
                label: '覆盖城市',
                value: '${summary.cityCount}',
                suffix: '个',
              ),
            ],
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        '年度趋势（差补金额）',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      '单位：元',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 205,
                  child: TrendLineChart(
                    values: state.monthlyAllowanceTrend(year),
                    xLabelBuilder: (value, length) => '${value.toInt()}月',
                    bottomInterval: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _DistributionCard(
            title: '城市统计',
            leadingLabel: '城市',
            items: cityItems,
          ),
          const SizedBox(height: 14),
          _DistributionCard(
            title: '项目统计',
            leadingLabel: '项目',
            items: projectItems,
          ),
        ],
      ),
    );
  }

  Future<void> _pickYear(
    BuildContext context,
    WidgetRef ref,
    int year,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(year),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      ref
          .read(tripControllerProvider.notifier)
          .focusMonth(DateTime(picked.year, 1, 1));
    }
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({
    required this.title,
    required this.leadingLabel,
    required this.items,
  });

  final String title;
  final String leadingLabel;
  final List<DistributionItem> items;

  @override
  Widget build(BuildContext context) {
    final totalDays = items.fold<int>(0, (sum, item) => sum + item.days);
    final totalAmount = items.fold<double>(0, (sum, item) => sum + item.amount);
    final maxDays = items.isEmpty
        ? 1
        : items.map((item) => item.days).reduce((a, b) => a > b ? a : b);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '$totalDays天  ${money(totalAmount)}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  leadingLabel,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Text(
                '出差天数',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 34),
              const Text(
                '差补金额',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                '暂无统计数据',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            for (var index = 0; index < items.length; index++) ...[
              ProgressStatRow(
                name: items[index].name,
                days: items[index].days,
                amount: items[index].amount,
                progress: items[index].days / maxDays,
              ),
              if (index != items.length - 1) const Divider(),
            ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
