import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_models.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

Future<void> showTripEditSheet(
  BuildContext context, {
  required DateTime date,
  TripRecord? record,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TripEditSheet(date: date, record: record),
  );
}

class TripEditSheet extends ConsumerStatefulWidget {
  const TripEditSheet({
    super.key,
    required this.date,
    this.record,
  });

  final DateTime date;
  final TripRecord? record;

  @override
  ConsumerState<TripEditSheet> createState() => _TripEditSheetState();
}

class _TripEditSheetState extends ConsumerState<TripEditSheet> {
  late DateTime _date;
  late String _project;
  late final TextEditingController _cityController;
  late final TextEditingController _rateController;
  late final TextEditingController _amountController;
  late final TextEditingController _reasonController;
  late final TextEditingController _transportController;
  late final TextEditingController _overtimeController;
  late final TextEditingController _noteController;
  bool _hasAccommodation = false;
  bool _hasOvertime = false;

  @override
  void initState() {
    super.initState();
    final state = ref.read(tripControllerProvider);
    final fallbackProject =
        state.projects.isEmpty ? '' : state.projects.first.name;
    final record = widget.record ?? TripRecord.blank(widget.date);
    _date = record.date;
    _project = record.project.isEmpty ? fallbackProject : record.project;
    final config = state.projectByName(_project);
    _cityController = TextEditingController(
      text: record.city.isEmpty ? (config?.defaultCity ?? '') : record.city,
    );
    _rateController = TextEditingController(
      text: record.allowanceRate == 0
          ? (config == null ? '' : config.allowanceRate.toStringAsFixed(0))
          : record.allowanceRate.toStringAsFixed(0),
    );
    _amountController = TextEditingController(
      text: record.allowanceAmount == 0
          ? ''
          : record.allowanceAmount.toStringAsFixed(0),
    );
    _reasonController = TextEditingController(
      text: record.reason.isEmpty
          ? (config?.reasonTemplate ?? '')
          : record.reason,
    );
    _transportController = TextEditingController(
      text: record.transport.isEmpty
          ? (config?.transport ?? '')
          : record.transport,
    );
    _overtimeController = TextEditingController(
      text: record.overtimeHours > 0 ? record.overtimeHours.toString() : '',
    );
    _noteController = TextEditingController(text: record.note);
    _hasAccommodation =
        record.hasAccommodation || (config?.hasAccommodation ?? false);
    _hasOvertime = record.hasOvertime;
  }

  @override
  void dispose() {
    _cityController.dispose();
    _rateController.dispose();
    _amountController.dispose();
    _reasonController.dispose();
    _transportController.dispose();
    _overtimeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tripControllerProvider);
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(top: 42, bottom: bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Material(
          color: Colors.white,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton(
                        tooltip: '关闭',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close,
                            size: 30, color: AppColors.muted),
                      ),
                      const Expanded(
                        child: Text(
                          '新增出差记录',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w900),
                        ),
                      ),
                      IconButton(
                        tooltip: '按项目批量生成',
                        onPressed: () {
                          final router = GoRouter.of(context);
                          Navigator.of(context).pop();
                          router.push('/batch-generate');
                        },
                        icon: const Icon(Icons.open_in_full,
                            color: AppColors.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _PickerRow(
                    label: '日期',
                    value: dateKey(_date),
                    onTap: _pickDate,
                  ),
                  _TextRow(
                      label: '城市', controller: _cityController, hint: '选择出差城市'),
                  if (state.projects.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 6),
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final router = GoRouter.of(context);
                          Navigator.of(context).pop();
                          router.go('/projects');
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('没有项目，去新增项目'),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: DropdownButtonFormField<String>(
                      value: _project.isEmpty ? null : _project,
                      decoration: const InputDecoration(labelText: '项目'),
                      items: [
                        for (final project in state.projects)
                          DropdownMenuItem(
                              value: project.name, child: Text(project.name)),
                      ],
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        _applyProject(state.projectByName(value));
                      },
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _TextRow(
                          label: '差补标准',
                          controller: _rateController,
                          hint: '220',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TextRow(
                          label: '差补金额',
                          controller: _amountController,
                          hint: '自动计算',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  _TextRow(
                      label: '出差事由',
                      controller: _reasonController,
                      hint: '填写出差事由'),
                  _TextRow(
                      label: '交通工具',
                      controller: _transportController,
                      hint: '请选择'),
                  _SwitchRow(
                    label: '住宿',
                    value: _hasAccommodation,
                    onChanged: (value) =>
                        setState(() => _hasAccommodation = value),
                  ),
                  _SwitchRow(
                    label: '是否加班',
                    value: _hasOvertime,
                    onChanged: (value) => setState(() => _hasOvertime = value),
                  ),
                  if (_hasOvertime)
                    _TextRow(
                      label: '加班时长',
                      controller: _overtimeController,
                      hint: '1.5',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  _TextRow(
                    label: '备注',
                    controller: _noteController,
                    hint: '选填',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: GhostButton(label: '重置', onPressed: _reset)),
                      const SizedBox(width: 14),
                      Expanded(
                          child: PrimaryButton(label: '保存', onPressed: _save)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = dayOnly(picked));
    }
  }

  void _applyProject(ProjectConfig? config) {
    if (config == null) {
      return;
    }
    setState(() {
      _project = config.name;
      _cityController.text = config.defaultCity;
      _rateController.text = config.allowanceRate.toStringAsFixed(0);
      _amountController.text = config.allowanceRate.toStringAsFixed(0);
      _reasonController.text = config.reasonTemplate;
      _transportController.text = config.transport;
      _hasAccommodation = config.hasAccommodation;
    });
  }

  void _reset() {
    final state = ref.read(tripControllerProvider);
    final config = state.projectByName(_project);
    setState(() {
      _cityController.text = config?.defaultCity ?? '';
      _rateController.text =
          config == null ? '' : config.allowanceRate.toStringAsFixed(0);
      _amountController.text =
          config == null ? '' : config.allowanceRate.toStringAsFixed(0);
      _reasonController.text = config?.reasonTemplate ?? '';
      _transportController.text = config?.transport ?? '';
      _hasAccommodation = config?.hasAccommodation ?? false;
      _hasOvertime = false;
      _overtimeController.clear();
      _noteController.clear();
    });
  }

  void _save() {
    final rate = double.tryParse(_rateController.text.trim()) ?? 0;
    final amount = double.tryParse(_amountController.text.trim()) ?? rate;
    final overtime = _hasOvertime
        ? (double.tryParse(_overtimeController.text.trim()) ?? 0.0)
        : 0.0;
    final record = TripRecord(
      date: _date,
      city: _cityController.text.trim(),
      project: _project,
      allowanceRate: rate,
      allowanceAmount: amount,
      reason: _reasonController.text.trim(),
      transport: _transportController.text.trim(),
      hasAccommodation: _hasAccommodation,
      note: _noteController.text.trim(),
      hasOvertime: _hasOvertime && overtime > 0,
      overtimeHours: overtime,
      status: widget.record?.status ??
          (_date.isBefore(dayOnly(DateTime.now()))
              ? TripStatus.finished
              : TripStatus.planned),
    );
    ref.read(tripControllerProvider.notifier).saveRecord(record);
    Navigator.of(context).pop();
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
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: InputDecorator(
          decoration: InputDecoration(labelText: label),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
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

class _TextRow extends StatelessWidget {
  const _TextRow({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          Text(value ? '是' : '否',
              style: const TextStyle(color: AppColors.muted, fontSize: 15)),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
