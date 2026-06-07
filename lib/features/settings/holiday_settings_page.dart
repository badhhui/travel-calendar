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
      actions: [
        TextButton(
          onPressed: () => _showEditHint(context),
          child: const Text('编辑',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
      ],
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
                  const Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('暂无法定节假日规则',
                        style: TextStyle(color: AppColors.muted)),
                  )
                else
                  for (var index = 0; index < official.length; index++)
                    _HolidayLine(
                      holiday: official[index],
                      onTap: () =>
                          _confirmDeleteHoliday(context, ref, official[index]),
                      showDivider: index != official.length - 1,
                    ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('自定义节假日',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                if (custom.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('暂无自定义节假日',
                        style: TextStyle(color: AppColors.muted)),
                  )
                else
                  for (var index = 0; index < custom.length; index++)
                    _HolidayLine(
                      holiday: custom[index],
                      onTap: () =>
                          _confirmDeleteHoliday(context, ref, custom[index]),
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
                Text('添加自定义节假日',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addCustomHoliday(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController(text: '自定义安排');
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
        content: TextField(controller: nameController),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('添加')),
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

  void _showEditHint(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('管理节假日'),
        content: const Text('点击任意节假日条目可删除该规则；点击底部按钮可新增自定义节假日。'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteHoliday(
    BuildContext context,
    WidgetRef ref,
    HolidayRule holiday,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除节假日'),
        content: Text('确定删除「${holiday.name}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(tripControllerProvider.notifier).deleteHoliday(holiday);
    }
  }
}

class _HolidayLine extends StatelessWidget {
  const _HolidayLine({
    required this.holiday,
    required this.onTap,
    required this.showDivider,
  });

  final HolidayRule holiday;
  final VoidCallback onTap;
  final bool showDivider;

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
                const CircleIcon(icon: Icons.calendar_month, size: 40),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    holiday.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  holiday.rangeLabel,
                  style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 14,
                      fontWeight: FontWeight.w800),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(indent: 66),
      ],
    );
  }
}
