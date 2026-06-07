import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/app_models.dart';
import '../../services/import_export_service.dart';
import '../../state/trip_controller.dart';
import '../../widgets/app_widgets.dart';

class ImportExportPage extends ConsumerWidget {
  const ImportExportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    return AppPage(
      title: '导入导出',
      leading: IconButton(
        tooltip: '返回',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.chevron_left),
      ),
      child: Column(
        children: [
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '导出数据',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                SettingRow(
                  icon: Icons.table_chart,
                  title: '导出为 Excel',
                  subtitle: '导出出差数据为 Excel 文件',
                  onTap: () => _exportExcel(context, state),
                ),
                SettingRow(
                  icon: Icons.description,
                  title: '导出为 CSV',
                  subtitle: '导出出差数据为 CSV 文件',
                  onTap: () => _exportCsv(context, state),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '导入数据',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                SettingRow(
                  icon: Icons.table_chart,
                  title: '从 Excel 导入',
                  subtitle: '从 Excel 文件导入出差数据',
                  onTap: () => _importExcel(context, ref),
                ),
                SettingRow(
                  icon: Icons.description,
                  title: '从 CSV 导入',
                  subtitle: '从 CSV 文件导入出差数据',
                  onTap: () => _importCsv(context, ref),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => _showGuide(context),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text(
              '导入导出说明',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportExcel(
    BuildContext context,
    TripCalendarState state,
  ) async {
    final records = state.recordsInMonth(state.focusedDay);
    final bytes = TripImportExportService.toExcelBytes(records);
    await _shareBytes(
      context,
      fileName: '出差记录_${state.focusedDay.year}_${state.focusedDay.month}.xlsx',
      bytes: bytes,
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  }

  Future<void> _exportCsv(BuildContext context, TripCalendarState state) async {
    final csv =
        TripImportExportService.toCsv(state.recordsInMonth(state.focusedDay));
    Clipboard.setData(ClipboardData(text: csv));
    await _shareBytes(
      context,
      fileName: '出差记录_${state.focusedDay.year}_${state.focusedDay.month}.csv',
      bytes: utf8.encode(csv),
      mimeType: 'text/csv',
    );
  }

  Future<void> _shareBytes(
    BuildContext context, {
    required String fileName,
    required List<int> bytes,
    required String mimeType,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: mimeType)],
      text: '出差日历导出',
    );
    if (context.mounted) {
      _toast(context, '$fileName 已准备分享');
    }
  }

  Future<void> _importCsv(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      final path = result?.files.single.path;
      if (path == null) {
        return;
      }
      final text = await File(path).readAsString();
      final records = TripImportExportService.fromCsv(text);
      _saveImportedRecords(ref, records);
      if (context.mounted) {
        _toast(context, '已导入 ${records.length} 条记录');
      }
    } catch (_) {
      if (context.mounted) {
        await _showCsvImport(context, ref);
      }
    }
  }

  Future<void> _importExcel(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    final path = result?.files.single.path;
    if (path == null) {
      return;
    }
    final bytes = await File(path).readAsBytes();
    final records =
        TripImportExportService.fromExcelBytes(Uint8List.fromList(bytes));
    _saveImportedRecords(ref, records);
    if (context.mounted) {
      _toast(context, '已导入 ${records.length} 条记录');
    }
  }

  Future<void> _showCsvImport(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final imported = await showDialog<bool>(
      context: context,
      builder: (context) => AppDialogFrame(
        icon: Icons.description,
        title: '粘贴 CSV',
        child: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(hintText: ''),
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
              label: '导入',
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ),
    );
    if (imported == true && context.mounted) {
      final records = TripImportExportService.fromCsv(controller.text);
      _saveImportedRecords(ref, records);
      _toast(context, '已导入 ${records.length} 条记录');
    }
  }

  void _saveImportedRecords(WidgetRef ref, List<TripRecord> records) {
    final tripController = ref.read(tripControllerProvider.notifier);
    for (final record in records) {
      tripController.saveRecord(record);
    }
  }

  void _showGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AppDialogFrame(
        icon: Icons.menu_book_outlined,
        title: '导入导出说明',
        child: const Text(
          'CSV 适合快速迁移和核对；Excel 适合分享、报销留档和表格整理。导入时会按日期覆盖同一天的出差记录。',
          textAlign: TextAlign.center,
          style: TextStyle(height: 1.45),
        ),
        actions: [
          Expanded(
            child: PrimaryButton(
              label: '知道了',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
