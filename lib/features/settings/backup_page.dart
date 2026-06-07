import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../services/import_export_service.dart';
import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

class BackupPage extends ConsumerWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tripControllerProvider);
    final last = state.backupLogs.isEmpty ? null : state.backupLogs.first;
    return AppPage(
      title: '备份与恢复',
      leading: IconButton(
        tooltip: '返回',
        onPressed: () => context.pop(),
        icon: const Icon(Icons.chevron_left),
      ),
      child: Column(
        children: [
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleIcon(
                        icon: Icons.cloud_upload_outlined, size: 54),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('云端备份',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 12),
                          const Text('上次备份时间',
                              style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(
                            last == null
                                ? '暂无备份'
                                : _formatBackupTime(last.time),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: '立即备份',
                  onPressed: () {
                    final json = TripImportExportService.toBackupJson(state);
                    Clipboard.setData(ClipboardData(text: json));
                    ref
                        .read(tripControllerProvider.notifier)
                        .addBackupLog('本地 JSON', 'clipboard://backup.json');
                    _toast(context, '备份 JSON 已复制到剪贴板');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 10, bottom: 2),
                  child: Row(
                    children: [
                      CircleIcon(icon: Icons.restore, size: 46),
                      SizedBox(width: 16),
                      Text('恢复数据',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                SettingRow(
                  icon: Icons.cloud_download_outlined,
                  title: '从云端恢复',
                  onTap: () {
                    _toast(context, '云端恢复暂未配置，请使用本地 JSON 恢复');
                  },
                ),
                SettingRow(
                  icon: Icons.folder_open,
                  title: '从本地文件恢复',
                  onTap: () => _showJsonRestore(context, ref),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(16),
            onTap: () => _confirmClear(context, ref),
            child: const Row(
              children: [
                CircleIcon(
                  icon: Icons.delete_outline,
                  color: AppColors.danger,
                  background: Color(0xFFFFEEEE),
                  size: 58,
                ),
                SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('清除所有数据',
                          style: TextStyle(
                              color: AppColors.danger,
                              fontSize: 18,
                              fontWeight: FontWeight.w900)),
                      SizedBox(height: 6),
                      Text('将永久删除所有数据且无法恢复，请谨慎操作。',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showJsonRestore(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final imported = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('粘贴备份 JSON'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(hintText: '粘贴备份 JSON 内容'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('恢复')),
        ],
      ),
    );
    if (imported == true && context.mounted) {
      ref.read(tripControllerProvider.notifier).importFromJson(controller.text);
      _toast(context, '数据已恢复');
    }
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除所有数据'),
        content: const Text('该操作不可恢复。确认继续吗？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('清除')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(tripControllerProvider.notifier).clearAll();
      _toast(context, '已清除所有记录');
    }
  }

  String _formatBackupTime(DateTime time) {
    return '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} '
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
