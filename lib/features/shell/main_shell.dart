import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';

typedef _Tab = ({IconData icon, IconData activeIcon, String label, String path});

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const List<_Tab> _tabs = [
    (icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Inicio', path: '/dashboard'),
    (icon: Icons.person_outline, activeIcon: Icons.person, label: 'Pacientes', path: '/patients'),
    (
      icon: Icons.notifications_outlined,
      activeIcon: Icons.notifications,
      label: 'Alertas',
      path: '/alert/000-2204-B',
    ),
    (
      icon: Icons.qr_code_scanner_outlined,
      activeIcon: Icons.qr_code_scanner,
      label: 'Escanear',
      path: '/scan',
    ),
  ];

  static int _currentIndex(String location) {
    if (location.startsWith('/patients')) return 1;
    if (location.startsWith('/alert')) return 2;
    if (location.startsWith('/medications')) return 2;
    if (location.startsWith('/scan')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _currentIndex(location);
    final deviceType = Responsive.deviceTypeOf(context);

    switch (deviceType) {
      case DeviceType.watch:
        return _WatchShell(currentIndex: currentIndex, tabs: _tabs, child: child);
      case DeviceType.mobile:
        return _MobileShell(currentIndex: currentIndex, tabs: _tabs, child: child);
      case DeviceType.tablet:
      case DeviceType.tv:
        return _RailShell(
          currentIndex: currentIndex,
          tabs: _tabs,
          extended: deviceType == DeviceType.tv,
          child: child,
        );
    }
  }
}

// ── Móvil: barra inferior clásica ─────────────────────────────────────────────
class _MobileShell extends StatelessWidget {
  const _MobileShell({required this.child, required this.tabs, required this.currentIndex});
  final Widget child;
  final List<_Tab> tabs;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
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
              children: List.generate(tabs.length, (i) {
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
class _WatchShell extends StatelessWidget {
  const _WatchShell({required this.child, required this.tabs, required this.currentIndex});
  final Widget child;
  final List<_Tab> tabs;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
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
                  children: List.generate(tabs.length, (i) {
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
class _RailShell extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
          ),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(child: child),
        ],
      ),
    );
  }
}
