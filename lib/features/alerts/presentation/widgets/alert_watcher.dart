import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';

/// US 5.1 — Envuelve el shell y muestra un Snackbar rojo cuando entra una
/// alerta nueva, esté donde esté el clínico dentro de la app.
class AlertWatcher extends ConsumerStatefulWidget {
  const AlertWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AlertWatcher> createState() => _AlertWatcherState();
}

class _AlertWatcherState extends ConsumerState<AlertWatcher> {
  /// Alertas ya vistas. La primera emisión del stream trae el historial
  /// completo: se marca como visto sin avisar, para no lanzar un Snackbar por
  /// cada alerta vieja al abrir la app.
  final _seen = <String>{};
  bool _primed = false;

  void _onAlerts(List<ClinicalAlert> alerts) {
    if (!_primed) {
      _seen.addAll(alerts.map((a) => a.id));
      _primed = true;
      return;
    }

    final fresh = alerts.where((a) => !_seen.contains(a.id)).toList();
    _seen.addAll(alerts.map((a) => a.id));
    if (fresh.isEmpty || !mounted) return;

    // Si llegan varias de golpe (una emisión toca varios umbrales) se anuncia
    // la más grave; el resto queda en la pestaña de Alertas.
    int rank(ClinicalAlert a) => a.severity == AlertSeverity.critical ? 0 : 1;
    fresh.sort((a, b) => rank(a).compareTo(rank(b)));
    final alert = fresh.first;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          backgroundColor: alert.severity == AlertSeverity.critical
              ? AppColors.red
              : AppColors.yellow,
          duration: const Duration(seconds: 6),
          content: Text(
            '${alert.patientName} · Hab. ${alert.room}\n${alert.message}',
            style: AppTextStyles.ui(
              size: 12,
              weight: FontWeight.w700,
              color: alert.severity == AlertSeverity.critical
                  ? Colors.white
                  : const Color(0xFF141414),
            ),
          ),
          action: SnackBarAction(
            label: 'VER',
            textColor: alert.severity == AlertSeverity.critical
                ? Colors.white
                : const Color(0xFF141414),
            onPressed: () => context.go('/alert/${alert.patientId}'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<List<ClinicalAlert>>(activeAlertsProvider, (_, next) => _onAlerts(next));
    return widget.child;
  }
}
