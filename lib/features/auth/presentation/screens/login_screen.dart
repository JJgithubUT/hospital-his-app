import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final notifier = ref.read(authProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Gap(32),
              // ── Logo ──────────────────────────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: RichText(
                  text: TextSpan(
                    text: 'Hospit',
                    style: AppTextStyles.mono(
                        size: 28, weight: FontWeight.w700, color: AppColors.white),
                    children: [
                      TextSpan(
                        text: 'OS',
                        style: AppTextStyles.mono(
                            size: 28,
                            weight: FontWeight.w700,
                            color: AppColors.pink),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Sistema de Gestión Hospitalaria',
                  style: AppTextStyles.uiCaption,
                ),
              ),
              const Gap(36),
              // ── Role selector ─────────────────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'ACCEDER COMO',
                  style: AppTextStyles.mono(size: 11, color: AppColors.muted),
                ),
              ),
              const Gap(8),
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
                  const Gap(8),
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
              const Gap(20),
              // ── Employee number (static display) ──────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Número de empleado',
                  style: AppTextStyles.uiCaption,
                ),
              ),
              const Gap(6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'EMP-00482',
                  style: AppTextStyles.mono(size: 13),
                ),
              ),
              const Gap(12),
              // ── PIN display ───────────────────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text('PIN de 6 dígitos', style: AppTextStyles.uiCaption),
              ),
              const Gap(6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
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
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: filled ? AppColors.pink : AppColors.border,
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                ),
              ),
              const Gap(16),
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
                      .map((d) => _KeypadButton(
                            label: d,
                            onTap: () => notifier.appendDigit(d),
                          )),
                  _KeypadButton(
                    label: '⌫',
                    color: AppColors.pink,
                    onTap: notifier.backspace,
                  ),
                ],
              ),
              const Gap(14),
              PrimaryButton(
                label: 'INGRESAR AL SISTEMA',
                onTap: () => context.go('/dashboard'),
              ),
              const Gap(16),
            ],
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.pink : AppColors.surface2,
          borderRadius: BorderRadius.circular(8),
          border: selected
              ? null
              : Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const Gap(4),
            Text(
              label,
              style: AppTextStyles.ui(
                size: 11,
                weight: FontWeight.w700,
                color: selected ? const Color(0xFF141414) : AppColors.muted,
              ),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface2,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.mono(size: 16, weight: FontWeight.w700, color: color),
        ),
      ),
    );
  }
}
