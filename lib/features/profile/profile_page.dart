import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPage(
      title: '出差日历',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(2, 6, 0, 12),
            child: Text(
              '设置与个人中心',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
          ),
          SoftCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(Icons.person,
                      color: AppColors.primary, size: 48),
                ),
                const SizedBox(width: 18),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('张三',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w900)),
                      SizedBox(height: 4),
                      Text('138*****1234',
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 15)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _showProfileEditor(context),
                  child: const Text('编辑资料',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 14),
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
                    icon: Icons.cloud_outlined,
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

  void _showProfileEditor(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('编辑资料'),
        content: const Text('当前版本为本地个人工具，资料仅用于展示；后续可接入头像、姓名和手机号的本地保存。'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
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
              subtitle: Text('可在导入导出或备份恢复中迁移'),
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
