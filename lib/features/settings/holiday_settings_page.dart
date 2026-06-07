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
          _HolidayGroup(
            emptyText: '暂无法定节假日规则',
            holidays: official,
            onTap: (holiday) => _editHolidayRange(context, ref, holiday),
            onDelete: (holiday) => ref
                .read(tripControllerProvider.notifier)
                .deleteHoliday(holiday),
          ),
          const SizedBox(height: 16),
          const Text(
            '自定义节假日',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          _HolidayGroup(
            emptyText: '暂无自定义节假日',
            holidays: custom,
            onTap: (holiday) => _editHolidayRange(context, ref, holiday),
            onDelete: (holiday) => ref
                .read(tripControllerProvider.notifier)
                .deleteHoliday(holiday),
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
    final range = await _showHolidayRangeDialog(
      context,
      initialRange: DateTimeRange(
        start: dayOnly(DateTime.now()),
        end: dayOnly(DateTime.now().add(const Duration(days: 1))),
      ),
    );
    if (range == null || !context.mounted) {
      return;
    }

    final nameController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AppDialogFrame(
        icon: Icons.event_outlined,
        title: '节假日名称',
        child: TextField(
          controller: nameController,
          textAlign: TextAlign.center,
          decoration: const InputDecoration(labelText: '名称', hintText: ''),
        ),
        actions: [
          Expanded(
            child: GhostButton(
              label: '取消',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: PrimaryButton(
              label: '添加',
              onPressed: () => Navigator.of(context).pop(true),
            ),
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
    final picked = await _showHolidayRangeDialog(
      context,
      initialRange: DateTimeRange(start: holiday.start, end: holiday.end),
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

  Future<DateTimeRange?> _showHolidayRangeDialog(
    BuildContext context, {
    required DateTimeRange initialRange,
  }) {
    var start = dayOnly(initialRange.start);
    var end = dayOnly(initialRange.end);
    return showDialog<DateTimeRange>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AppDialogFrame(
          icon: Icons.event_available,
          title: '设置日期范围',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DateLine(
                label: '开始日期',
                value: dateKey(start),
                onTap: () async {
                  final picked = await _pickDateWithYear(context, start);
                  if (picked != null) {
                    setState(() {
                      start = dayOnly(picked);
                      if (end.isBefore(start)) {
                        end = start;
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 10),
              _DateLine(
                label: '结束日期',
                value: dateKey(end),
                onTap: () async {
                  final picked = await _pickDateWithYear(context, end);
                  if (picked != null) {
                    setState(() {
                      end = dayOnly(picked);
                      if (end.isBefore(start)) {
                        start = end;
                      }
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            Expanded(
              child: GhostButton(
                label: '取消',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: '保存',
                onPressed: () => Navigator.of(context).pop(
                  DateTimeRange(start: start, end: end),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<DateTime?> _pickDateWithYear(
    BuildContext context,
    DateTime initialDate,
  ) async {
    final year = await showAppYearPicker(
      context,
      initialYear: initialDate.year,
    );
    if (year == null || !context.mounted) {
      return null;
    }
    final lastDay = DateTime(year, initialDate.month + 1, 0).day;
    return showDatePicker(
      context: context,
      initialDate: DateTime(
        year,
        initialDate.month,
        initialDate.day.clamp(1, lastDay).toInt(),
      ),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
  }
}

class _HolidayGroup extends StatelessWidget {
  const _HolidayGroup({
    required this.emptyText,
    required this.holidays,
    required this.onTap,
    required this.onDelete,
  });

  final String emptyText;
  final List<HolidayRule> holidays;
  final ValueChanged<HolidayRule> onTap;
  final ValueChanged<HolidayRule> onDelete;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          if (holidays.isEmpty)
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Center(
                  child: Text(
                    emptyText,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              ),
            )
          else
            for (var index = 0; index < holidays.length; index++)
              _HolidayLine(
                holiday: holidays[index],
                onTap: () => onTap(holidays[index]),
                onDelete: () => onDelete(holidays[index]),
                showDivider: index != holidays.length - 1,
              ),
        ],
      ),
    );
  }
}

class _DateLine extends StatelessWidget {
  const _DateLine({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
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
