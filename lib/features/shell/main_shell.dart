import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/features/alerts/presentation/widgets/alert_watcher.dart';
import 'package:new_flutter_test/features/auth/presentation/widgets/profile_sheet.dart';

typedef _Tab = ({IconData icon, IconData activeIcon, String label, String path});

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const _home = (
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
    label: 'Inicio',
    path: '/dashboard',
  );
  static const _patients = (
    icon: Icons.person_outline,
    activeIcon: Icons.person,
    label: 'Pacientes',
    path: '/patients',
  );
  static const _alerts = (
    icon: Icons.notifications_outlined,
    activeIcon: Icons.notifications,
    label: 'Alertas',
    path: '/alerts',
  );
  static const _scan = (
    icon: Icons.qr_code_scanner_outlined,
    activeIcon: Icons.qr_code_scanner,
    label: 'Escanear',
    path: '/scan',
  );
  static const _inventory = (
    icon: Icons.inventory_2_outlined,
    activeIcon: Icons.inventory_2,
    label: 'Farmacia',
    path: '/inventory',
  );
  static const _users = (
    icon: Icons.group_outlined,
    activeIcon: Icons.group,
    label: 'Usuarios',
    path: '/users',
  );

  /// US 1.1: la barra inferior se adapta al rol.
  static List<_Tab> tabsFor(UserRole? role) => switch (role) {
    UserRole.farmaceutico => const [_home, _inventory],
    UserRole.administrador => const [_home, _users, _patients, _alerts],
    _ => const [_home, _patients, _alerts, _scan],
  };

  /// La ruta activa puede no ser la de ninguna pestaña (p. ej. `/medications`);
  /// se resuelve al prefijo más largo que coincida.
  static int _currentIndex(String location, List<_Tab> tabs) {
    if (location.startsWith('/medications') || location.startsWith('/admission')) {
      final i = tabs.indexWhere((t) => t.path == '/patients');
      return i == -1 ? 0 : i;
    }
    if (location.startsWith('/alert')) {
      final i = tabs.indexWhere((t) => t.path == '/alerts');
      return i == -1 ? 0 : i;
    }
    final i = tabs.indexWhere((t) => t.path != '/dashboard' && location.startsWith(t.path));
    return i == -1 ? 0 : i;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final tabs = tabsFor(ref.watch(currentUserProvider)?.role);
    final currentIndex = _currentIndex(location, tabs);
    final deviceType = Responsive.deviceTypeOf(context);

    // US 5.1: el aviso de alerta crítica debe interrumpir esté donde esté.
    return AlertWatcher(
      child: switch (deviceType) {
        DeviceType.watch => _WatchShell(currentIndex: currentIndex, tabs: tabs, child: child),
        DeviceType.mobile => _MobileShell(currentIndex: currentIndex, tabs: tabs, child: child),
        DeviceType.tablet || DeviceType.tv => _RailShell(
          currentIndex: currentIndex,
          tabs: tabs,
          extended: deviceType == DeviceType.tv,
          child: child,
        ),
      },
    );
  }
}

// ── Móvil: barra inferior clásica ─────────────────────────────────────────────
class _MobileShell extends ConsumerWidget {
  const _MobileShell({required this.child, required this.tabs, required this.currentIndex});
  final Widget child;
  final List<_Tab> tabs;
  final int currentIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
          color: AppColors.surface,
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                ...List.generate(tabs.length, (i) {
                  final tab = tabs[i];
                  final active = currentIndex == i;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.go(tab.path),
                      child: Icon(
                        active ? tab.activeIcon : tab.icon,
                        color: active ? AppColors.pink : AppColors.muted,
                        size: 22,
                      ),
                    ),
                  );
                }),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showProfileSheet(context),
                    child: const Icon(Icons.account_circle_outlined, color: AppColors.muted, size: 22),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Reloj inteligente: sin barra inferior permanente (no hay espacio) ────────
// Se muestra una tira compacta de iconos arriba (tamaño mínimo táctil de
// una esfera de reloj) y el resto de la pantalla es contenido.
class _WatchShell extends ConsumerWidget {
  const _WatchShell({required this.child, required this.tabs, required this.currentIndex});
  final Widget child;
  final List<_Tab> tabs;
  final int currentIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hPad = Responsive.screenPadding(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 30,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad + 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ...List.generate(tabs.length, (i) {
                      final tab = tabs[i];
                      final active = currentIndex == i;
                      return GestureDetector(
                        onTap: () => context.go(tab.path),
                        child: Icon(
                          active ? tab.activeIcon : tab.icon,
                          color: active ? AppColors.pink : AppColors.muted,
                          size: 15,
                        ),
                      );
                    }),
                    GestureDetector(
                      onTap: () => showProfileSheet(context),
                      child: const Icon(Icons.account_circle_outlined, color: AppColors.muted, size: 15),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

// ── Tablet / TV: riel lateral navegable con foco (D-pad / control remoto) ────
class _RailShell extends ConsumerWidget {
  const _RailShell({
    required this.child,
    required this.tabs,
    required this.currentIndex,
    required this.extended,
  });

  final Widget child;
  final List<_Tab> tabs;
  final int currentIndex;
  final bool extended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: AppColors.surface,
            selectedIndex: currentIndex,
            extended: extended,
            minWidth: 64,
            minExtendedWidth: 200,
            useIndicator: true,
            indicatorColor: AppColors.pink.withOpacity(0.22),
            selectedIconTheme: const IconThemeData(color: AppColors.pink, size: 26),
            unselectedIconTheme: const IconThemeData(color: AppColors.muted, size: 22),
            selectedLabelTextStyle: AppTextStyles.ui(
              size: 13,
              weight: FontWeight.w700,
              color: AppColors.pink,
            ),
            unselectedLabelTextStyle: AppTextStyles.ui(size: 13, color: AppColors.muted),
            onDestinationSelected: (i) => context.go(tabs[i].path),
            labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            destinations: [
              for (final tab in tabs)
                NavigationRailDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.activeIcon),
                  label: Text(tab.label),
                ),
            ],
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GestureDetector(
                    onTap: () => showProfileSheet(context),
                    child: const Icon(
                      Icons.account_circle_outlined,
                      color: AppColors.muted,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(child: child),
        ],
      ),
    );
  }
}
