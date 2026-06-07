import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import 'trip_edit_sheet.dart';

class TripDetailPage extends ConsumerWidget {
  const TripDetailPage({
    super.key,
    required this.date,
  });

  final DateTime date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final record = state.recordOn(date);
    return AppPage(
      title: '${date.month}月${date.day}日 ${weekdayLabel(date)}',
      leading: IconButton(
        tooltip: '返回',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.chevron_left),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              showTripEditSheet(context, date: date, record: record),
          child: const Text(
            '编辑',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
      ],
      child: record == null
          ? _EmptyDetail(date: date)
          : Column(
              children: [
                SoftCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(
                    children: [
                      _DetailRow(
                          icon: Icons.location_on,
                          label: '城市',
                          value: record.city),
                      _DetailRow(
                          icon: Icons.work, label: '项目', value: record.project),
                      _DetailRow(
                        icon: Icons.description,
                        label: '差补标准',
                        value: '${money(record.allowanceRate)}/天',
                        muted: true,
                      ),
                      _DetailRow(
                        icon: Icons.payments,
                        label: '差补金额',
                        value: money(record.allowanceAmount),
                        valueColor: AppColors.warning,
                      ),
                      _DetailRow(
                          icon: Icons.assignment,
                          label: '出差事由',
                          value: record.reason),
                      _DetailRow(
                          icon: Icons.directions_railway,
                          label: '交通工具',
                          value: record.transport),
                      _DetailRow(
                          icon: Icons.hotel,
                          label: '住宿',
                          value: record.hasAccommodation ? '是' : '否'),
                      _DetailRow(
                        icon: Icons.chat_bubble,
                        label: '备注',
                        value: record.note.isEmpty ? '-' : record.note,
                        multiline: true,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '加班记录',
                    style: TextStyle(
                      color:
                          record.hasOvertime ? AppColors.text : AppColors.muted,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SoftCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.access_time,
                        label: '加班',
                        value: record.hasOvertime ? '是' : '否',
                      ),
                      _DetailRow(
                        icon: Icons.person_add_alt_1,
                        label: '加班时长',
                        value: record.hasOvertime
                            ? '${record.overtimeHours}h'
                            : '-',
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                  onPressed: () => _confirmDelete(context, ref),
                  child: const Text('删除本条记录'),
                ),
              ],
            ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除记录'),
        content: const Text('删除后将从日历和统计中移除。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(tripControllerProvider.notifier).deleteRecord(date);
      context.pop();
    }
  }
}

class _EmptyDetail extends StatelessWidget {
  const _EmptyDetail({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        children: [
          const CircleIcon(icon: Icons.event_available, size: 56),
          const SizedBox(height: 14),
          const Text('这一天还没有出差记录',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('可以逐日录入，也可以按项目批量生成一段时间内的记录。',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          PrimaryButton(
            label: '新增记录',
            onPressed: () => showTripEditSheet(context, date: date),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.muted = false,
    this.multiline = false,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool muted;
  final bool multiline;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              CircleIcon(
                  icon: icon,
                  size: 34,
                  background: AppColors.primary,
                  color: Colors.white),
              const SizedBox(width: 16),
              Text(label,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: valueColor ??
                        (muted ? AppColors.muted : AppColors.text),
                    fontSize: 16,
                    height: multiline ? 1.35 : 1.1,
                    fontWeight: muted ? FontWeight.w700 : FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(indent: 54),
      ],
    );
  }
}
