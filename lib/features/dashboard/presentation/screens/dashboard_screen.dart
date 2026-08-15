import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';
import 'package:new_flutter_test/features/auth/presentation/widgets/profile_sheet.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patients = ref.watch(patientsProvider);
    final critical = ref.watch(criticalPatientsProvider);
    final pending = ref.watch(pendingMedicationsProvider);
    final user = ref.watch(currentUserProvider);

    final stableCount = patients.where((p) => p.status == PatientStatus.stable).length;
    // Puede no haber datos aún (primer frame antes de que responda RTDB).
    final pendingMed = pending.isEmpty ? null : pending.first;

    final isWatch = Responsive.isWatch(context);
    final scale = Responsive.scale(context);
    final actionColumns = Responsive.gridColumns(context, mobile: 2);

    final statCards = [
      StatCard(value: '${patients.length}', label: 'Pacientes', color: AppColors.white),
      StatCard(value: '${pending.length}', label: 'Pendientes', color: AppColors.yellow),
      StatCard(value: '$stableCount', label: 'Estables', color: AppColors.green),
    ];

    return Scaffold(
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(16 * scale),
              // ── Header ────────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Buenos días,', style: AppTextStyles.uiCaption.scaledBy(scale)),
                        Text(
                          user?.name ?? '—',
                          style: AppTextStyles.ui(
                            size: 16,
                            weight: FontWeight.w700,
                          ).scaledBy(scale),
                        ),
                      ],
                    ),
                  ),
                  FocusableTap(
                    onTap: () => showProfileSheet(context),
                    borderRadius: 18,
                    child: Container(
                      width: 36 * scale,
                      height: 36 * scale,
                      decoration: const BoxDecoration(color: AppColors.pink, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(
                        user?.initials ?? '··',
                        style: AppTextStyles.ui(
                          size: 13,
                          weight: FontWeight.w700,
                          color: const Color(0xFF141414),
                        ).scaledBy(scale),
                      ),
                    ),
                  ),
                ],
              ),
              Gap(14 * scale),

              // ── Critical alert banner ──────────────────────────────────────
              if (critical.isNotEmpty)
                CriticalBanner(
                  message: '${critical.length} Alerta Crítica',
                  sub: 'Hab. ${critical.first.room} · SpO₂ ${critical.first.vitals.spo2}%',
                  onTap: () => context.go('/alert/${critical.first.id}'),
                ),
              if (critical.isNotEmpty) Gap(12 * scale),

              // ── Stats: en reloj se apilan, resto en fila ───────────────────
              if (isWatch)
                Column(
                  children: [
                    for (final c in statCards) ...[c, const Gap(6)],
                  ],
                )
              else
                Row(
                  children: [
                    for (var i = 0; i < statCards.length; i++) ...[
                      Expanded(child: statCards[i]),
                      if (i != statCards.length - 1) const Gap(6),
                    ],
                  ],
                ),
              Gap(14 * scale),

              // ── Quick actions ─────────────────────────────────────────────
              const SectionHeader('Acciones rápidas'),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: actionColumns,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: isWatch ? 3.4 : 1.8,
                children: [
                  _ActionCard(
                    title: 'Escanear QR',
                    sub: 'Verificar paciente',
                    onTap: () => context.go('/scan'),
                  ),
                  _ActionCard(
                    title: 'Signos Vitales',
                    sub: 'Captura rápida',
                    // Al paciente más urgente; si no hay, a la lista.
                    onTap: () {
                      final target = critical.firstOrNull ?? patients.firstOrNull;
                      context.go(target == null ? '/patients' : '/vitals/${target.id}');
                    },
                  ),
                  _ActionCard(
                    title: 'Medicamentos',
                    sub: 'Check-list turno',
                    onTap: () => context.go('/medications'),
                  ),
                  _ActionCard(
                    title: 'Mis Camas',
                    sub: 'Piso 2',
                    onTap: () => context.go('/patients'),
                  ),
                ],
              ),
              Gap(14 * scale),

              // ── Next task ─────────────────────────────────────────────────
              if (pendingMed != null) ...[
                const SectionHeader('Próxima tarea'),
                FocusableTap(
                  onTap: () => context.go('/medications'),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      border: const Border(left: BorderSide(color: AppColors.pink, width: 3)),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 10 * scale),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${pendingMed.name} ${pendingMed.dose} · ${pendingMed.route.name.toUpperCase()}',
                                style: AppTextStyles.ui(
                                  size: 11,
                                  weight: FontWeight.w700,
                                ).scaledBy(scale),
                              ),
                              Text(
                                '${pendingMed.patientName} — Hab. ${pendingMed.room}',
                                style: AppTextStyles.uiCaption.scaledBy(scale),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${pendingMed.scheduledTime.hour.toString().padLeft(2, '0')}:${pendingMed.scheduledTime.minute.toString().padLeft(2, '0')}',
                          style: AppTextStyles.mono(
                            size: 12,
                            color: AppColors.yellow,
                          ).scaledBy(scale),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              Gap(24 * scale),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Quick action card ─────────────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.title, required this.sub, required this.onTap});

  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return FocusableTap(
      onTap: onTap,
      borderRadius: 10,
      child: Container(
        padding: EdgeInsets.all(12 * scale),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            //Text(emoji, style: TextStyle(fontSize: 20 * scale)),
            Gap(4 * scale),
            Text(title, style: AppTextStyles.ui(size: 11, weight: FontWeight.w700).scaledBy(scale)),
            Text(sub, style: AppTextStyles.uiCaption.scaledBy(scale)),
          ],
        ),
      ),
    );
  }
}
