import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final notifier = ref.read(authProvider.notifier);
    final scale = Responsive.scale(context);
    final isWatch = Responsive.isWatch(context);

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.isLarge(context) ? 420 : double.infinity),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: Responsive.screenPadding(context)),
              child: Column(
                children: [
                  Gap(isWatch ? 12 : 32 * scale),
                  // ── Logo ──────────────────────────────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: RichText(
                      text: TextSpan(
                        text: 'Hospit',
                        style: AppTextStyles.mono(
                                size: 28, weight: FontWeight.w700, color: AppColors.white)
                            .scaledBy(scale),
                        children: [
                          TextSpan(
                            text: 'OS',
                            style: AppTextStyles.mono(
                                    size: 28, weight: FontWeight.w700, color: AppColors.pink)
                                .scaledBy(scale),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isWatch) ...[
                    Gap(4 * scale),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Sistema de Gestión Hospitalaria',
                        style: AppTextStyles.uiCaption.scaledBy(scale),
                      ),
                    ),
                  ],
                  Gap(isWatch ? 12 : 36 * scale),
                  // ── Role selector ─────────────────────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ACCEDER COMO',
                      style: AppTextStyles.mono(size: 11, color: AppColors.muted).scaledBy(scale),
                    ),
                  ),
                  Gap(8 * scale),
                  Row(
                    children: [
                      Expanded(
                        child: _RoleCard(
                          emoji: '🩺',
                          label: 'Médico',
                          selected: auth.role == UserRole.doctor,
                          onTap: () => notifier.selectRole(UserRole.doctor),
                        ),
                      ),
                      Gap(8 * scale),
                      Expanded(
                        child: _RoleCard(
                          emoji: '💉',
                          label: 'Enfermería',
                          selected: auth.role == UserRole.nurse,
                          onTap: () => notifier.selectRole(UserRole.nurse),
                        ),
                      ),
                    ],
                  ),
                  Gap(20 * scale),
                  // ── Employee number (static display) ──────────────────────────
                  if (!isWatch) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Número de empleado', style: AppTextStyles.uiCaption.scaledBy(scale)),
                    ),
                    Gap(6 * scale),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12 * scale),
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('EMP-00482', style: AppTextStyles.mono(size: 13).scaledBy(scale)),
                    ),
                    Gap(12 * scale),
                  ],
                  // ── PIN display ───────────────────────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('PIN de 6 dígitos', style: AppTextStyles.uiCaption.scaledBy(scale)),
                  ),
                  Gap(6 * scale),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 14 * scale),
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      border: Border.all(color: AppColors.pink),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(6, (i) {
                        final filled = i < auth.pin.length;
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 6 * scale),
                          width: 10 * scale,
                          height: 10 * scale,
                          decoration: BoxDecoration(
                            color: filled ? AppColors.pink : AppColors.border,
                            shape: BoxShape.circle,
                          ),
                        );
                      }),
                    ),
                  ),
                  Gap(16 * scale),
                  // ── Numeric keypad ────────────────────────────────────────────
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 2.2,
                    children: [
                      ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '*', '0']
                          .map((d) => _KeypadButton(label: d, onTap: () => notifier.appendDigit(d))),
                      _KeypadButton(label: '⌫', color: AppColors.pink, onTap: notifier.backspace),
                    ],
                  ),
                  Gap(14 * scale),
                  PrimaryButton(
                    label: 'INGRESAR AL SISTEMA',
                    onTap: () => context.go('/dashboard'),
                  ),
                  Gap(16 * scale),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Role card ─────────────────────────────────────────────────────────────────
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return FocusableTap(
      onTap: onTap,
      borderRadius: 8,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 12 * scale),
        decoration: BoxDecoration(
          color: selected ? AppColors.pink : AppColors.surface2,
          borderRadius: BorderRadius.circular(8),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: 20 * scale)),
            Gap(4 * scale),
            Text(
              label,
              style: AppTextStyles.ui(
                size: 11,
                weight: FontWeight.w700,
                color: selected ? const Color(0xFF141414) : AppColors.muted,
              ).scaledBy(scale),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Keypad button ─────────────────────────────────────────────────────────────
class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.onTap,
    this.color = AppColors.white,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return FocusableTap(
      onTap: onTap,
      borderRadius: 8,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface2,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.mono(size: 16, weight: FontWeight.w700, color: color)
              .scaledBy(scale),
        ),
      ),
    );
  }
}
