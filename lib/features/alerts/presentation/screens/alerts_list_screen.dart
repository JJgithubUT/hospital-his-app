import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

/// US 5.1 — Historial de eventos críticos. Escucha `/alertas` en tiempo real.
class AlertsListScreen extends ConsumerWidget {
  const AlertsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsProvider);
    final active = alerts.where((a) => !a.handled).length;
    final scale = Responsive.scale(context);
    final hPad = Responsive.screenPadding(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 16 * scale, hPad, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Alertas',
                      style: AppTextStyles.ui(size: 16, weight: FontWeight.w700).scaledBy(scale),
                    ),
                  ),
                  if (active > 0) ...[
                    const PulsingDot(color: AppColors.red, size: 8),
                    Gap(6 * scale),
                  ],
                  Text(
                    '$active sin atender',
                    style: AppTextStyles.mono(
                      size: 11,
                      color: active > 0 ? AppColors.red : AppColors.muted,
                    ).scaledBy(scale),
                  ),
                ],
              ),
            ),
            Gap(12 * scale),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
                  child: alerts.isEmpty
                      ? Center(
                          child: Text(
                            'Sin eventos registrados',
                            style: AppTextStyles.uiCaption.scaledBy(scale),
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          itemCount: alerts.length,
                          separatorBuilder: (_, _) => Gap(6 * scale),
                          itemBuilder: (_, i) => _AlertRow(alert: alerts[i]),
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

class _AlertRow extends ConsumerWidget {
  const _AlertRow({required this.alert});
  final ClinicalAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = Responsive.scale(context);
    final color = alert.severity == AlertSeverity.critical ? AppColors.red : AppColors.yellow;

    return Opacity(
      opacity: alert.handled ? 0.45 : 1,
      child: FocusableTap(
        onTap: () => context.go('/alert/${alert.patientId}'),
        borderRadius: 10,
        child: Container(
          padding: EdgeInsets.all(10 * scale),
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border(left: BorderSide(color: color, width: 3)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.message,
                      style: AppTextStyles.ui(
                        size: 11,
                        weight: FontWeight.w700,
                        color: color,
                      ).scaledBy(scale),
                    ),
                    Text(
                      '${alert.patientName} · Hab. ${alert.room} · '
                      '${_hhmm(alert.createdAt)}',
                      style: AppTextStyles.uiCaption.scaledBy(scale),
                    ),
                  ],
                ),
              ),
              if (alert.handled)
                MutedTag('ATENDIDA')
              else
                FocusableTap(
                  onTap: () => ref.read(alertsControllerProvider).acknowledge(alert.id),
                  borderRadius: 4,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 4 * scale),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      'ATENDER',
                      style: AppTextStyles.mono(
                        size: 9,
                        weight: FontWeight.w700,
                        color: alert.severity == AlertSeverity.critical
                            ? Colors.white
                            : const Color(0xFF141414),
                      ).scaledBy(scale),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
