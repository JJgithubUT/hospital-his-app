import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

/// US 1.2 — Lista de usuarios con FAB para alta. Sin carga de imágenes.
class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    final scale = Responsive.scale(context);
    final hPad = Responsive.screenPadding(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.pink,
        foregroundColor: const Color(0xFF141414),
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.person_add_alt_1, size: 18),
        label: Text(
          'Nuevo usuario',
          style: AppTextStyles.ui(
            size: 12,
            weight: FontWeight.w700,
            color: const Color(0xFF141414),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 16 * scale, hPad, 0),
              child: RichText(
                text: TextSpan(
                  text: 'Usuarios ',
                  style: AppTextStyles.ui(size: 16, weight: FontWeight.w700).scaledBy(scale),
                  children: [
                    TextSpan(
                      text: '(${users.length})',
                      style: AppTextStyles.mono(size: 13, color: AppColors.muted).scaledBy(scale),
                    ),
                  ],
                ),
              ),
            ),
            Gap(12 * scale),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 80),
                    itemCount: users.length,
                    separatorBuilder: (_, _) => Gap(6 * scale),
                    itemBuilder: (_, i) => _UserRow(user: users[i]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserRow extends ConsumerWidget {
  const _UserRow({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = Responsive.scale(context);
    final controller = ref.read(usersControllerProvider);

    return Opacity(
      opacity: user.active ? 1 : 0.45,
      child: Container(
        padding: EdgeInsets.all(10 * scale),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: user.blocked ? AppColors.red : AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: AppTextStyles.ui(size: 12, weight: FontWeight.w700).scaledBy(scale),
                  ),
                  Text(
                    '${user.role.name} · ${user.code ?? user.email ?? '—'}',
                    style: AppTextStyles.uiCaption.scaledBy(scale),
                  ),
                  if (user.blocked) ...[
                    Gap(4 * scale),
                    Text(
                      'BLOQUEADO por intentos de PIN',
                      style: AppTextStyles.mono(size: 9, color: AppColors.red).scaledBy(scale),
                    ),
                  ],
                ],
              ),
            ),
            if (user.blocked)
              FocusableTap(
                onTap: () => controller.unblock(user.id),
                borderRadius: 4,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                  child: Text(
                    'DESBLOQUEAR',
                    style: AppTextStyles.mono(
                      size: 9,
                      weight: FontWeight.w700,
                      color: AppColors.yellow,
                    ).scaledBy(scale),
                  ),
                ),
              ),
            Switch(
              value: user.active,
              activeThumbColor: AppColors.pink,
              onChanged: (v) => controller.setActive(user.id, v),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Formulario de alta ────────────────────────────────────────────────────────
void _openForm(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (_) => const _NewUserSheet(),
  );
}

class _NewUserSheet extends ConsumerStatefulWidget {
  const _NewUserSheet();

  @override
  ConsumerState<_NewUserSheet> createState() => _NewUserSheetState();
}

class _NewUserSheetState extends ConsumerState<_NewUserSheet> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  UserRole _role = UserRole.medico;
  bool _saving = false;
  NewCredentials? _result;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _clinical => ref.read(usersControllerProvider).isClinical(_role);

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return;
    if (!_clinical && _email.text.trim().isEmpty) return;

    setState(() => _saving = true);
    final creds = await ref
        .read(usersControllerProvider)
        .create(
          name: _name.text.trim(),
          role: _role,
          email: _email.text,
          password: _password.text.isEmpty ? '123456' : _password.text,
        );

    if (!mounted) return;
    setState(() {
      _saving = false;
      _result = creds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _result == null ? 'Nuevo usuario' : 'Usuario creado',
              style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale),
            ),
            Gap(14 * scale),

            // Tras crear un clínico hay que mostrar el código y el PIN: se
            // generan aquí y no se pueden recuperar de otro modo.
            if (_result != null) ...[
              _CredentialTile(label: 'Código', value: _result!.code ?? _result!.email ?? '—'),
              Gap(6 * scale),
              _CredentialTile(label: 'PIN', value: _result!.pin ?? '(contraseña definida)'),
              Gap(16 * scale),
              PrimaryButton(label: 'LISTO', onTap: () => Navigator.of(context).pop()),
            ] else ...[
              AppTextField(label: 'Nombre', controller: _name, hint: 'Dra. Sofía Cabrera'),
              Gap(12 * scale),
              Text('Rol', style: AppTextStyles.uiCaption.scaledBy(scale)),
              Gap(6 * scale),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final role in UserRole.values)
                    FocusableTap(
                      onTap: () => setState(() => _role = role),
                      borderRadius: 4,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 6 * scale),
                        decoration: BoxDecoration(
                          color: _role == role ? AppColors.pink : AppColors.surface3,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          role.name,
                          style: AppTextStyles.mono(
                            size: 10,
                            weight: FontWeight.w700,
                            color: _role == role ? const Color(0xFF141414) : AppColors.muted,
                          ).scaledBy(scale),
                        ),
                      ),
                    ),
                ],
              ),
              Gap(12 * scale),

              // Campos dinámicos: clínicos reciben código + PIN autogenerados;
              // gestión necesita correo y contraseña.
              if (_clinical)
                Text(
                  'Se generarán automáticamente un código y un PIN de 6 dígitos.',
                  style: AppTextStyles.uiCaption.scaledBy(scale),
                )
              else ...[
                AppTextField(label: 'Correo', controller: _email, hint: 'nombre@hospital.demo'),
                Gap(12 * scale),
                AppTextField(label: 'Contraseña', controller: _password, hint: '123456'),
              ],
              Gap(18 * scale),
              PrimaryButton(
                label: _saving ? 'GUARDANDO…' : 'CREAR USUARIO',
                onTap: _saving ? () {} : _save,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CredentialTile extends StatelessWidget {
  const _CredentialTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12 * scale),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.uiCaption.scaledBy(scale)),
          Text(
            value,
            style: AppTextStyles.mono(
              size: 18,
              weight: FontWeight.w700,
              color: AppColors.pink,
            ).scaledBy(scale),
          ),
        ],
      ),
    );
  }
}
