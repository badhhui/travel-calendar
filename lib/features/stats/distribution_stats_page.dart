import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

enum DistributionKind { city, project }

class DistributionStatsPage extends ConsumerWidget {
  const DistributionStatsPage({
    super.key,
    required this.kind,
  });

  final DistributionKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final month = state.focusedDay;
    final items = kind == DistributionKind.city
        ? state.distributionByCity(month)
        : state.distributionByProject(month);
    final totalDays = items.fold<int>(0, (sum, item) => sum + item.days);
    final totalAmount = items.fold<double>(0, (sum, item) => sum + item.amount);
    final maxDays = items.isEmpty
        ? 1
        : items.map((item) => item.days).reduce((a, b) => a > b ? a : b);
    final title = kind == DistributionKind.city ? '城市统计' : '项目统计';

    return AppPage(
      title: title,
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
          const SizedBox(height: 16),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        kind == DistributionKind.city ? '城市' : '项目',
                        style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                    const Text('出差天数',
                        style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(width: 34),
                    const Text('差补金额',
                        style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('暂无统计数据',
                        style: TextStyle(color: AppColors.muted)),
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
                const SizedBox(height: 96),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('合计',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w900)),
                      ),
                      Text('$totalDays天',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                      const SizedBox(width: 46),
                      Text(money(totalAmount),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                    ],
                  ),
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
