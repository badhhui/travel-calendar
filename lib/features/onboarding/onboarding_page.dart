import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/trip_controller.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: SoftCard(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 92,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.18),
                          blurRadius: 22,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.flight_takeoff,
                        color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '出差日历',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '出差一站式，差旅更省心',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned(
                          bottom: 8,
                          child: Container(
                            width: 260,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(80),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 32,
                          child: Icon(
                            Icons.luggage,
                            color: AppColors.primary,
                            size: 156,
                            shadows: [
                              Shadow(
                                color: AppColors.primary.withOpacity(0.16),
                                blurRadius: 18,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                        ),
                        const Positioned(
                          left: 24,
                          top: 40,
                          child: Icon(Icons.apartment,
                              color: Color(0xFFB8D5FF), size: 82),
                        ),
                        const Positioned(
                          right: 24,
                          top: 16,
                          child: Icon(Icons.location_city,
                              color: Color(0xFFB8D5FF), size: 98),
                        ),
                        const Positioned(
                          top: 24,
                          child: Icon(Icons.airplanemode_active,
                              color: Color(0xFF8EC0FF), size: 42),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _FeatureLine(icon: Icons.bolt, text: '少操作 · 可迁移 · 易复盘'),
                  const _FeatureLine(
                      icon: Icons.calendar_month, text: '日历即入口，按项目生成'),
                  const _FeatureLine(
                      icon: Icons.folder_zip_outlined, text: '本地备份快恢复，统计更清晰'),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: '开始使用',
                    onPressed: () {
                      ref
                          .read(tripControllerProvider.notifier)
                          .completeOnboarding();
                      context.go('/calendar');
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleIcon(icon: icon, size: 34),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
