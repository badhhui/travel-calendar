import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

const appDisplayVersion = '1.0.2';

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
                  icon: Icons.currency_yen,
                  title: '默认差补',
                  subtitle:
                      '${ref.watch(tripControllerProvider).defaultAllowanceRate.toStringAsFixed(0)} 元/天',
                  onTap: () => _showDefaultAllowanceDialog(context, ref),
                ),
                SettingRow(
                  icon: Icons.calendar_month,
                  title: '节假日设置',
                  onTap: () => context.push('/settings/holidays'),
                ),
                SettingRow(
                  icon: Icons.ios_share,
                  title: '导入导出',
                  onTap: () => context.push('/settings/import-export'),
                ),
                SettingRow(
                  icon: Icons.folder_zip_outlined,
                  title: '备份与恢复',
                  onTap: () => context.push('/settings/backup'),
                ),
                SettingRow(
                  icon: Icons.info_outline,
                  title: '关于我们',
                  onTap: () => _showAbout(context),
                  showDivider: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDefaultAllowanceDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final state = ref.read(tripControllerProvider);
    final controller = TextEditingController(
      text: state.defaultAllowanceRate.toStringAsFixed(0),
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AppDialogFrame(
        icon: Icons.currency_yen,
        title: '默认差补',
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            labelText: '元/天',
            hintText: '',
          ),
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
              label: '保存',
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final value = double.tryParse(controller.text.trim()) ?? 210;
      ref.read(tripControllerProvider.notifier).updateDefaultAllowanceRate(
            value <= 0 ? 210 : value,
          );
    }
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: AppColors.primary,
                  size: 42,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '出差日历',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              const Text(
                '少操作 · 可迁移 · 易复盘',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '版本号',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      appDisplayVersion,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '本地优先的个人差旅记录工具，帮助你管理出差日期、项目、城市、差补与节假日避让。',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, height: 1.45),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: '知道了',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
