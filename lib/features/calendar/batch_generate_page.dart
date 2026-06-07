import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

class BatchGeneratePage extends ConsumerStatefulWidget {
  const BatchGeneratePage({super.key});

  @override
  ConsumerState<BatchGeneratePage> createState() => _BatchGeneratePageState();
}

class _BatchGeneratePageState extends ConsumerState<BatchGeneratePage> {
  late String _project;
  late final TextEditingController _cityController;
  late final TextEditingController _rateController;
  late final TextEditingController _reasonController;
  late final TextEditingController _transportController;
  DateTimeRange _range = DateTimeRange(
    start: dayOnly(DateTime.now()),
    end: dayOnly(DateTime.now()).add(const Duration(days: 4)),
  );
  Set<int> _weekdays = {1, 2, 3, 4, 5};
  bool _hasAccommodation = false;
  bool _useProjectOvertime = true;
  bool _avoidHolidays = true;

  @override
  void initState() {
    super.initState();
    final state = ref.read(tripControllerProvider);
    final config = state.projects.isEmpty ? null : state.projects.first;
    _project = config?.name ?? '';
    _cityController = TextEditingController(text: config?.defaultCity ?? '');
    _rateController = TextEditingController(
        text: config == null ? '' : config.allowanceRate.toStringAsFixed(0));
    _reasonController =
        TextEditingController(text: config?.reasonTemplate ?? '');
    _transportController = TextEditingController(text: config?.transport ?? '');
    _hasAccommodation = config?.hasAccommodation ?? false;
  }

  @override
  void dispose() {
    _cityController.dispose();
    _rateController.dispose();
    _reasonController.dispose();
    _transportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tripControllerProvider);
    final count = _generateCount(state);
    final config = state.projectByName(_project);
    return AppPage(
      title: '批量生成（按项目）',
      leading: IconButton(
        tooltip: '返回',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.chevron_left),
      ),
      child: Column(
        children: [
          if (state.projects.isEmpty) ...[
            SoftCard(
              child: Column(
                children: [
                  const CircleIcon(icon: Icons.work_outline, size: 56),
                  const SizedBox(height: 14),
                  const Text('请先新增项目',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text('批量生成会读取项目里的默认城市、差补和加班规则。',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: '去新增项目',
                    icon: Icons.add,
                    onPressed: () => context.go('/projects'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                _PickerRow(
                  label: '项目',
                  value: _project,
                  onTap: () => _pickProject(state.projects),
                ),
                _TextLine(label: '城市', controller: _cityController),
                _PickerRow(
                  label: '日期范围',
                  value: '${dateKey(_range.start)} 至 ${dateKey(_range.end)}',
                  onTap: _pickRange,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 88,
                        child: Text('重复规则',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w900)),
                      ),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.end,
                          children: [
                            for (var weekday = 1; weekday <= 7; weekday++)
                              FilterChip(
                                label: Text('周${shortWeekdayLabel(weekday)}'),
                                selected: _weekdays.contains(weekday),
                                selectedColor: AppColors.primarySoft,
                                checkmarkColor: AppColors.primary,
                                labelStyle: TextStyle(
                                  color: _weekdays.contains(weekday)
                                      ? AppColors.primary
                                      : AppColors.text,
                                  fontWeight: FontWeight.w800,
                                ),
                                side:
                                    const BorderSide(color: AppColors.primary),
                                onSelected: (selected) {
                                  setState(() {
                                    final next = Set<int>.from(_weekdays);
                                    selected
                                        ? next.add(weekday)
                                        : next.remove(weekday);
                                    _weekdays = next;
                                  });
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                _TextLine(
                    label: '差补标准', controller: _rateController, suffix: '/天'),
                _TextLine(label: '事由模板', controller: _reasonController),
                _TextLine(label: '交通工具', controller: _transportController),
                _SwitchLine(
                  label: '住宿',
                  value: _hasAccommodation,
                  onChanged: (value) =>
                      setState(() => _hasAccommodation = value),
                ),
                _SwitchLine(
                  label: '节假日避让',
                  value: _avoidHolidays,
                  onChanged: (value) => setState(() => _avoidHolidays = value),
                ),
                _SwitchLine(
                  label: '加班规则',
                  value: _useProjectOvertime,
                  caption: config == null
                      ? '按项目设置'
                      : '按项目设置（${config.overtimeRule}）',
                  onChanged: (value) =>
                      setState(() => _useProjectOvertime = value),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: '生成 $count 条记录',
            onPressed: count == 0 || _project.isEmpty ? null : _submit,
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => _showExample(context),
            icon: const Icon(Icons.help_outline),
            label: const Text('查看示例',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: _range,
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  Future<void> _pickProject(List<ProjectConfig> projects) async {
    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先新增项目')),
      );
      return;
    }
    final picked = await showModalBottomSheet<ProjectConfig>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final project in projects)
                ListTile(
                  title: Text(project.name,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                      '${project.defaultCity} · ${money(project.allowanceRate)}/天'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pop(project),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _project = picked.name;
        _cityController.text = picked.defaultCity;
        _rateController.text = picked.allowanceRate.toStringAsFixed(0);
        _reasonController.text = picked.reasonTemplate;
        _transportController.text = picked.transport;
        _hasAccommodation = picked.hasAccommodation;
      });
    }
  }

  int _generateCount(TripCalendarState state) {
    var count = 0;
    var cursor = dayOnly(_range.start);
    final end = dayOnly(_range.end);
    while (!cursor.isAfter(end)) {
      if (_weekdays.contains(cursor.weekday) &&
          (!_avoidHolidays || state.holidayOn(cursor) == null)) {
        count++;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return count;
  }

  void _submit() {
    final draft = BatchGenerateDraft(
      project: _project,
      city: _cityController.text.trim(),
      start: _range.start,
      end: _range.end,
      weekdays: _weekdays,
      allowanceRate: double.tryParse(_rateController.text.trim()) ?? 0,
      reason: _reasonController.text.trim(),
      transport: _transportController.text.trim(),
      hasAccommodation: _hasAccommodation,
      useProjectOvertime: _useProjectOvertime,
      avoidHolidays: _avoidHolidays,
    );
    ref.read(tripControllerProvider.notifier).batchGenerate(draft);
    context.go('/calendar');
  }

  void _showExample(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('批量生成示例'),
        content: const Text(
          '例如选择项目 A、日期范围为周一到周五，并开启节假日避让，系统会只在符合规则的工作日生成出差记录。',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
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
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            SizedBox(
              width: 88,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900)),
            ),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _TextLine extends StatelessWidget {
  const _TextLine({
    required this.label,
    required this.controller,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(label,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.right,
              keyboardType:
                  suffix == null ? TextInputType.text : TextInputType.number,
              decoration: InputDecoration(
                suffixText: suffix,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchLine extends StatelessWidget {
  const _SwitchLine({
    required this.label,
    required this.value,
    required this.onChanged,
    this.caption,
    this.showDivider = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? caption;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              SizedBox(
                width: 88,
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900)),
              ),
              Expanded(
                child: Text(
                  caption ?? (value ? '是' : '否'),
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: AppColors.muted, fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
        if (showDivider) const Divider(),
      ],
    );
  }
}
