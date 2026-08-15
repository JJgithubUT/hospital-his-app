import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';

/// Se abre al tocar el avatar con las iniciales del usuario. Muestra sus
/// datos de sesión y permite cerrar sesión.
Future<void> showProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    builder: (_) => const _ProfileSheet(),
  );
}

class _ProfileSheet extends ConsumerStatefulWidget {
  const _ProfileSheet();

  @override
  ConsumerState<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends ConsumerState<_ProfileSheet> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await ref.read(authProvider.notifier).signOut();
    if (mounted) {
      Navigator.of(context).pop();
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final scale = Responsive.scale(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20 * scale, 20 * scale, 20 * scale, 24 * scale),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48 * scale,
              height: 48 * scale,
              decoration: const BoxDecoration(color: AppColors.pink, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text(
                user?.initials ?? '··',
                style: AppTextStyles.ui(
                  size: 16,
                  weight: FontWeight.w700,
                  color: const Color(0xFF141414),
                ).scaledBy(scale),
              ),
            ),
            Gap(10 * scale),
            Text(
              user?.name ?? '—',
              style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale),
            ),
            Gap(2 * scale),
            Text(
              user?.role.name ?? '',
              style: AppTextStyles.uiCaption.scaledBy(scale),
            ),
            if (user?.email != null) ...[
              Gap(2 * scale),
              Text(user!.email!, style: AppTextStyles.uiCaption.scaledBy(scale)),
            ] else if (user?.code != null) ...[
              Gap(2 * scale),
              Text(user!.code!, style: AppTextStyles.uiCaption.scaledBy(scale)),
            ],
            Gap(20 * scale),
            SizedBox(
              width: double.infinity,
              child: FocusableTap(
                onTap: _loggingOut ? () {} : _logout,
                borderRadius: 8,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12 * scale),
                  decoration: BoxDecoration(
                    color: AppColors.surface3,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.red),
                  ),
                  child: Text(
                    _loggingOut ? 'CERRANDO SESIÓN…' : 'CERRAR SESIÓN',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.ui(
                      size: 11,
                      weight: FontWeight.w700,
                      color: AppColors.red,
                    ).scaledBy(scale),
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
