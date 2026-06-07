import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    return AppPage(
      title: '项目管理',
      actions: [
        IconButton(
          tooltip: '新增项目',
          onPressed: () => _showProjectSheet(context),
          icon: const Icon(Icons.add, color: AppColors.primary, size: 34),
        ),
      ],
      child: Column(
        children: [
          if (state.projects.isEmpty)
            SoftCard(
              child: Column(
                children: [
                  const CircleIcon(icon: Icons.work_outline, size: 56),
                  const SizedBox(height: 14),
                  const Text('还没有项目',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  const Text('先建立项目配置，之后就能按项目批量生成出差记录。',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: '新增项目',
                    icon: Icons.add,
                    onPressed: () => _showProjectSheet(context),
                  ),
                ],
              ),
            )
          else
            for (final project in state.projects)
              _ProjectCard(
                project: project,
                onToggle: (value) => ref
                    .read(tripControllerProvider.notifier)
                    .updateProject(project.copyWith(enabled: value)),
                onEdit: () => _showProjectSheet(context, project: project),
              ),
        ],
      ),
    );
  }

  void _showProjectSheet(BuildContext context, {ProjectConfig? project}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ProjectEditSheet(project: project),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.project,
    required this.onToggle,
    required this.onEdit,
  });

  final ProjectConfig project;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  project.name,
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w900),
                ),
              ),
              Switch(value: project.enabled, onChanged: onToggle),
            ],
          ),
          const SizedBox(height: 4),
          _ProjectLine(
            icon: Icons.apartment,
            label: '默认城市',
            value: project.defaultCity,
            onTap: onEdit,
          ),
          _ProjectLine(
            icon: Icons.currency_yen,
            label: '差补标准',
            value: '${money(project.allowanceRate)}/天',
            onTap: onEdit,
          ),
          _ProjectLine(
            icon: Icons.date_range,
            label: '项目周期',
            value: _projectRangeLabel(project),
            onTap: onEdit,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  String _projectRangeLabel(ProjectConfig project) {
    if (project.startDate == null || project.endDate == null) {
      return '未设置';
    }
    return '${dateKey(project.startDate!)} 至 ${dateKey(project.endDate!)}';
  }
}

class _ProjectLine extends StatelessWidget {
  const _ProjectLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 28),
                const SizedBox(width: 16),
                Text(label,
                    style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                const Spacer(),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(indent: 44),
      ],
    );
  }
}

class _ProjectEditSheet extends ConsumerStatefulWidget {
  const _ProjectEditSheet({this.project});

  final ProjectConfig? project;

  @override
  ConsumerState<_ProjectEditSheet> createState() => _ProjectEditSheetState();
}

class _ProjectEditSheetState extends ConsumerState<_ProjectEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  late final TextEditingController _rateController;
  late final TextEditingController _reasonController;
  late final TextEditingController _transportController;
  bool _enabled = true;
  bool _hasAccommodation = false;
  DateTimeRange? _dateRange;
  bool _avoidHolidays = true;

  @override
  void initState() {
    super.initState();
    final state = ref.read(tripControllerProvider);
    final project = widget.project ??
        ProjectConfig(
          name: '项目${state.projects.length + 1}',
          defaultCity: '',
          allowanceRate: 0,
          enabled: true,
          reasonTemplate: '',
          transport: '',
          hasAccommodation: false,
        );
    _nameController = TextEditingController(text: project.name);
    _cityController = TextEditingController(text: project.defaultCity);
    _rateController =
        TextEditingController(text: project.allowanceRate.toStringAsFixed(0));
    _reasonController = TextEditingController(text: project.reasonTemplate);
    _transportController = TextEditingController(text: project.transport);
    _enabled = project.enabled;
    _hasAccommodation = project.hasAccommodation;
    if (project.startDate != null && project.endDate != null) {
      _dateRange = DateTimeRange(
        start: project.startDate!,
        end: project.endDate!,
      );
    }
    _avoidHolidays = project.avoidHolidays;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _rateController.dispose();
    _reasonController.dispose();
    _transportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(top: 48, bottom: bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Material(
          color: Colors.white,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.project == null ? '新增项目' : '编辑项目',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 14),
                  _Field(label: '项目名称', controller: _nameController),
                  _Field(label: '默认城市', controller: _cityController),
                  _Field(
                      label: '差补标准',
                      controller: _rateController,
                      keyboardType: TextInputType.number),
                  _ProjectDateRangeRow(
                    range: _dateRange,
                    onTap: _pickDateRange,
                  ),
                  _Field(label: '事由模板', controller: _reasonController),
                  _Field(label: '交通工具', controller: _transportController),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('启用项目',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    value: _enabled,
                    onChanged: (value) => setState(() => _enabled = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('默认住宿',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    value: _hasAccommodation,
                    onChanged: (value) =>
                        setState(() => _hasAccommodation = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('排除节假日',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: const Text('创建项目时自动生成记录会跳过节假日'),
                    value: _avoidHolidays,
                    onChanged: (value) =>
                        setState(() => _avoidHolidays = value),
                  ),
                  const SizedBox(height: 10),
                  if (widget.project != null) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      onPressed: _delete,
                      child: const Text('删除项目'),
                    ),
                    const SizedBox(height: 10),
                  ],
                  PrimaryButton(label: '保存', onPressed: _save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    final project = ProjectConfig(
      name: _nameController.text.trim().isEmpty
          ? '未命名项目'
          : _nameController.text.trim(),
      defaultCity: _cityController.text.trim(),
      allowanceRate: double.tryParse(_rateController.text.trim()) ?? 0,
      enabled: _enabled,
      reasonTemplate: _reasonController.text.trim(),
      transport: _transportController.text.trim(),
      hasAccommodation: _hasAccommodation,
      startDate: _dateRange?.start,
      endDate: _dateRange?.end,
      avoidHolidays: _avoidHolidays,
    );
    final controller = ref.read(tripControllerProvider.notifier);
    if (widget.project == null) {
      controller.addProject(project);
      if (_dateRange != null) {
        controller.batchGenerate(
          BatchGenerateDraft(
            project: project.name,
            city: project.defaultCity,
            start: _dateRange!.start,
            end: _dateRange!.end,
            weekdays: const {1, 2, 3, 4, 5, 6, 7},
            allowanceRate: project.allowanceRate,
            reason: project.reasonTemplate,
            transport: project.transport,
            hasAccommodation: project.hasAccommodation,
            avoidHolidays: project.avoidHolidays,
          ),
        );
      }
    } else {
      controller.replaceProject(widget.project!.name, project);
    }
    Navigator.of(context).pop();
  }

  Future<void> _pickDateRange() async {
    final now = dayOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: _dateRange ?? DateTimeRange(start: now, end: now),
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除项目'),
        content: const Text('删除项目不会删除已有出差记录，但之后不能继续用它批量生成。'),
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
    if (confirmed == true && mounted) {
      ref
          .read(tripControllerProvider.notifier)
          .deleteProject(widget.project!.name);
      Navigator.of(context).pop();
    }
  }
}

class _ProjectDateRangeRow extends StatelessWidget {
  const _ProjectDateRangeRow({
    required this.range,
    required this.onTap,
  });

  final DateTimeRange? range;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final value = range == null
        ? '请选择'
        : '${dateKey(range!.start)} 至 ${dateKey(range!.end)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: InputDecorator(
          decoration: const InputDecoration(labelText: '日期范围'),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
