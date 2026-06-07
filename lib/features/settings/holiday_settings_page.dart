import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

class HolidaySettingsPage extends ConsumerWidget {
  const HolidaySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final official =
        state.holidays.where((holiday) => holiday.isOfficial).toList();
    final custom =
        state.holidays.where((holiday) => !holiday.isOfficial).toList();
    return AppPage(
      title: '节假日设置',
      leading: IconButton(
        tooltip: '返回',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.chevron_left),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text.rich(
            TextSpan(
              text: '法定节假日',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              children: [
                TextSpan(
                  text: '（自动）',
                  style: TextStyle(color: AppColors.muted, fontSize: 15),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                if (official.isEmpty)
                  const SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Center(
                        child: Text(
                          '暂无法定节假日规则',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                  )
                else
                  for (var index = 0; index < official.length; index++)
                    _HolidayLine(
                      holiday: official[index],
                      onTap: () =>
                          _editHolidayRange(context, ref, official[index]),
                      onDelete: () => ref
                          .read(tripControllerProvider.notifier)
                          .deleteHoliday(official[index]),
                      showDivider: index != official.length - 1,
                    ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '自定义节假日',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                if (custom.isEmpty)
                  const SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Center(
                        child: Text(
                          '暂无自定义节假日',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                  )
                else
                  for (var index = 0; index < custom.length; index++)
                    _HolidayLine(
                      holiday: custom[index],
                      onTap: () =>
                          _editHolidayRange(context, ref, custom[index]),
                      onDelete: () => ref
                          .read(tripControllerProvider.notifier)
                          .deleteHoliday(custom[index]),
                      showDivider: index != custom.length - 1,
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.all(12),
            onTap: () => _addCustomHoliday(context, ref),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline, color: AppColors.primary),
                SizedBox(width: 10),
                Text(
                  '添加自定义节假日',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addCustomHoliday(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: DateTimeRange(
        start: DateTime.now(),
        end: DateTime.now().add(const Duration(days: 1)),
      ),
    );
    if (range == null || !context.mounted) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('节假日名称'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: ''),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('添加'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(tripControllerProvider.notifier).addHoliday(
            HolidayRule(
              name: nameController.text.trim().isEmpty
                  ? '自定义安排'
                  : nameController.text.trim(),
              start: range.start,
              end: range.end,
              isOfficial: false,
            ),
          );
    }
  }

  Future<void> _editHolidayRange(
    BuildContext context,
    WidgetRef ref,
    HolidayRule holiday,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: DateTimeRange(start: holiday.start, end: holiday.end),
    );
    if (picked != null) {
      ref.read(tripControllerProvider.notifier).updateHoliday(
            holiday,
            HolidayRule(
              name: holiday.name,
              start: picked.start,
              end: picked.end,
              isOfficial: holiday.isOfficial,
            ),
          );
    }
  }
}

class _HolidayLine extends StatelessWidget {
  const _HolidayLine({
    required this.holiday,
    required this.onTap,
    required this.onDelete,
    required this.showDivider,
  });

  final HolidayRule holiday;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Dismissible(
          key: ValueKey(
            '${holiday.name}-${dateKey(holiday.start)}-${dateKey(holiday.end)}',
          ),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 18),
            color: AppColors.danger,
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => onDelete(),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  CircleIcon(icon: _holidayIcon(holiday.name), size: 40),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Text(
                      holiday.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    holiday.rangeLabel,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
            ),
          ),
        ),
        if (showDivider) const Divider(indent: 66),
      ],
    );
  }

  IconData _holidayIcon(String name) {
    if (name.contains('元旦')) return Icons.celebration_outlined;
    if (name.contains('春节')) return Icons.local_fire_department_outlined;
    if (name.contains('清明')) return Icons.spa_outlined;
    if (name.contains('劳动')) return Icons.construction_outlined;
    if (name.contains('端午')) return Icons.sailing_outlined;
    if (name.contains('中秋')) return Icons.nightlight_round;
    if (name.contains('国庆')) return Icons.flag_outlined;
    return Icons.event_outlined;
  }
}
