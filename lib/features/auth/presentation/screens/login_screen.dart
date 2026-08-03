import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

/// US 1.1 — la misma pantalla sirve a los dos métodos de acceso.
enum _LoginTab { clinico, gestion }

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _userCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _LoginTab _tab = _LoginTab.clinico;

  @override
  void dispose() {
    _userCodeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final notifier = ref.read(authProvider.notifier);
    final success = await notifier.submit();
    if (success && mounted) context.go('/dashboard');
  }

  Future<void> _submitEmail() async {
    final notifier = ref.read(authProvider.notifier);
    final success = await notifier.submitEmail(_emailController.text, _passwordController.text);
    if (success && mounted) context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final notifier = ref.read(authProvider.notifier);
    final scale = Responsive.scale(context);
    final isWatch = Responsive.isWatch(context);
    final isSubmitting = auth.status == AuthStatus.submitting;
    final isLocked = auth.status == AuthStatus.locked;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.isLarge(context) ? 420 : double.infinity,
            ),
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
                          size: 28,
                          weight: FontWeight.w700,
                          color: AppColors.white,
                        ).scaledBy(scale),
                        children: [
                          TextSpan(
                            text: 'OS',
                            style: AppTextStyles.mono(
                              size: 28,
                              weight: FontWeight.w700,
                              color: AppColors.pink,
                            ).scaledBy(scale),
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
                  Gap(isWatch ? 12 : 24 * scale),

                  // ── Selector de método de acceso (US 1.1) ────────────────────
                  Row(
                    children: [
                      for (final tab in _LoginTab.values) ...[
                        Expanded(
                          child: FocusableTap(
                            onTap: () => setState(() => _tab = tab),
                            borderRadius: 8,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 10 * scale),
                              decoration: BoxDecoration(
                                color: _tab == tab ? AppColors.surface3 : AppColors.surface2,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _tab == tab ? AppColors.pink : AppColors.border,
                                ),
                              ),
                              child: Text(
                                tab == _LoginTab.clinico ? 'Personal Clínico' : 'Gestión',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.ui(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: _tab == tab ? AppColors.pink : AppColors.muted,
                                ).scaledBy(scale),
                              ),
                            ),
                          ),
                        ),
                        if (tab != _LoginTab.values.last) Gap(6 * scale),
                      ],
                    ],
                  ),
                  Gap(isWatch ? 12 : 20 * scale),

                  if (_tab == _LoginTab.gestion) ...[
                    AppTextField(
                      label: 'Correo',
                      controller: _emailController,
                      hint: 'admin@hospital.demo',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    Gap(12 * scale),
                    AppTextField(
                      label: 'Contraseña',
                      controller: _passwordController,
                      hint: '••••••',
                    ),
                    if (auth.errorMessage != null) ...[
                      Gap(8 * scale),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          auth.errorMessage!,
                          style: AppTextStyles.uiCaption
                              .copyWith(color: AppColors.red)
                              .scaledBy(scale),
                        ),
                      ),
                    ],
                    Gap(18 * scale),
                    PrimaryButton(
                      label: isSubmitting ? 'VALIDANDO…' : 'INGRESAR AL SISTEMA',
                      onTap: isSubmitting ? () {} : _submitEmail,
                    ),
                  ],

                  // ── User code field ───────────────────────────────────────────
                  if (_tab == _LoginTab.clinico) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Código de Usuario',
                        style: AppTextStyles.uiCaption.scaledBy(scale),
                      ),
                    ),
                    Gap(6 * scale),
                    TextField(
                      controller: _userCodeController,
                      enabled: !isSubmitting,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.done,
                      style: AppTextStyles.mono(
                        size: 14,
                        weight: FontWeight.w700,
                        color: AppColors.white,
                      ).scaledBy(scale),
                      onChanged: notifier.setUserCode,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'EJ. MED-1027',
                        hintStyle: AppTextStyles.mono(
                          size: 13,
                          color: AppColors.muted,
                        ).scaledBy(scale),
                        filled: true,
                        fillColor: AppColors.surface2,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12 * scale,
                          vertical: 14 * scale,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.pink),
                        ),
                      ),
                    ),
                    Gap(20 * scale),
                    // ── PIN display ───────────────────────────────────────────────
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'PIN de 6 dígitos',
                        style: AppTextStyles.uiCaption.scaledBy(scale),
                      ),
                    ),
                    Gap(6 * scale),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 14 * scale),
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        border: Border.all(
                          color: auth.status == AuthStatus.error || isLocked
                              ? AppColors.red
                              : AppColors.pink,
                        ),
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
                    if (auth.errorMessage != null) ...[
                      Gap(8 * scale),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          auth.errorMessage!,
                          style: AppTextStyles.uiCaption
                              .copyWith(color: AppColors.red)
                              .scaledBy(scale),
                        ),
                      ),
                    ],
                    Gap(16 * scale),
                    // ── Numeric keypad ────────────────────────────────────────────
                    Opacity(
                      opacity: isSubmitting || isLocked ? 0.4 : 1,
                      child: IgnorePointer(
                        ignoring: isSubmitting || isLocked,
                        child: GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                          childAspectRatio: 2.2,
                          children: [
                            ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '*', '0'].map(
                              (d) => _KeypadButton(label: d, onTap: () => notifier.appendDigit(d)),
                            ),
                            _KeypadButton(
                              label: '⌫',
                              color: AppColors.pink,
                              onTap: notifier.backspace,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Gap(14 * scale),
                    PrimaryButton(
                      label: isSubmitting ? 'VALIDANDO…' : 'INGRESAR AL SISTEMA',
                      onTap: notifier.canSubmit ? _submit : () {},
                    ),
                  ],
                  Gap(10 * scale),
                  // US 3.1: acceso sin autenticación para usar el dispositivo
                  // como monitor de un paciente.
                  FocusableTap(
                    onTap: () => context.go('/simulator'),
                    borderRadius: 10,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 12 * scale),
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'MODO SIMULADOR',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.ui(size: 11, color: AppColors.blue).scaledBy(scale),
                      ),
                    ),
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

// ── Keypad button ─────────────────────────────────────────────────────────────
class _KeypadButton extends StatelessWidget {
  const _KeypadButton({required this.label, required this.onTap, this.color = AppColors.white});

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
          style: AppTextStyles.mono(
            size: 16,
            weight: FontWeight.w700,
            color: color,
          ).scaledBy(scale),
        ),
      ),
    );
  }
}
