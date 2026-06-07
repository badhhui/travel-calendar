import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/app_widgets.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: '设置',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(2, 6, 0, 12),
            child: Text(
              '设置中心',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
          ),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                SettingRow(
                    icon: Icons.settings,
                    title: '基础设置',
                    onTap: () => _showBasicSettings(context)),
                SettingRow(
                    icon: Icons.currency_yen,
                    title: '差补标准设置',
                    onTap: () => context.go('/projects')),
                SettingRow(
                    icon: Icons.access_time,
                    title: '加班规则设置',
                    onTap: () => context.push('/stats/overtime')),
                SettingRow(
                    icon: Icons.calendar_month,
                    title: '节假日设置',
                    onTap: () => context.push('/settings/holidays')),
                SettingRow(
                    icon: Icons.notifications_none,
                    title: '提醒设置',
                    onTap: () => _showReminderSettings(context)),
                SettingRow(
                    icon: Icons.ios_share,
                    title: '导入导出',
                    onTap: () => context.push('/settings/import-export')),
                SettingRow(
                    icon: Icons.folder_zip_outlined,
                    title: '备份与恢复',
                    onTap: () => context.push('/settings/backup')),
                SettingRow(
                  icon: Icons.info_outline,
                  title: '关于我们',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: '出差日历',
                    applicationVersion: '1.0.0',
                    children: const [Text('少操作、可迁移、易复盘的个人差旅记录工具。')],
                  ),
                  showDivider: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showBasicSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            SwitchListTile(
              value: true,
              onChanged: null,
              title: Text('离线优先'),
              subtitle: Text('所有记录默认保存在本机'),
            ),
            ListTile(
              leading: Icon(Icons.storage_outlined),
              title: Text('本地数据'),
              subtitle: Text('可在导入导出或本地备份中迁移'),
            ),
          ],
        ),
      ),
    );
  }

  void _showReminderSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            SwitchListTile(
              value: false,
              onChanged: null,
              title: Text('出差前提醒'),
              subtitle: Text('提醒能力将在接入系统通知权限后启用'),
            ),
            SwitchListTile(
              value: false,
              onChanged: null,
              title: Text('月末报销核对'),
              subtitle: Text('可先通过统计页和导出功能完成核对'),
            ),
          ],
        ),
      ),
    );
  }
}
