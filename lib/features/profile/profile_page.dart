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
                    icon: Icons.calendar_month,
                    title: '节假日设置',
                    onTap: () => context.push('/settings/holidays')),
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
}
