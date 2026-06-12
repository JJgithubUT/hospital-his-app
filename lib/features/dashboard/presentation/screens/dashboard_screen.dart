import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patients = ref.watch(patientsProvider);
    final critical = ref.watch(criticalPatientsProvider);
    final meds = ref.watch(medicationsProvider);

    final stableCount = patients.where((p) => p.status.name == 'stable').length;
    final pendingMed = meds.firstWhere(
      (m) => m.status.name == 'pending',
      orElse: () => meds.first,
    );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(16),
              // ── Header ────────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Buenos días,', style: AppTextStyles.uiCaption),
                        Text(
                          'Enf. Ramírez',
                          style: AppTextStyles.ui(
                              size: 16, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.pink,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'LR',
                      style: AppTextStyles.ui(
                          size: 13,
                          weight: FontWeight.w700,
                          color: Color(0xFF141414)),
                    ),
                  ),
                ],
              ),
              const Gap(14),

              // ── Critical alert banner ──────────────────────────────────────
              if (critical.isNotEmpty)
                CriticalBanner(
                  message: '${critical.length} Alerta Crítica',
                  sub: 'Hab. ${critical.first.room} · SpO₂ ${critical.first.vitals.spo2}%',
                  onTap: () => context.go('/alert/${critical.first.id}'),
                ),
              if (critical.isNotEmpty) const Gap(12),

              // ── Stats row ─────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '${patients.length}',
                      label: 'Pacientes',
                      color: AppColors.white,
                    ),
                  ),
                  const Gap(6),
                  Expanded(
                    child: StatCard(
                      value: '${meds.where((m) => m.status.name == 'pending').length}',
                      label: 'Pendientes',
                      color: AppColors.yellow,
                    ),
                  ),
                  const Gap(6),
                  Expanded(
                    child: StatCard(
                      value: '$stableCount',
                      label: 'Estables',
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
              const Gap(14),

              // ── Quick actions ─────────────────────────────────────────────
              const SectionHeader('Acciones rápidas'),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 1.8,
                children: [
                  _ActionCard(
                    emoji: '📷',
                    title: 'Escanear QR',
                    sub: 'Verificar paciente',
                    onTap: () {},
                  ),
                  _ActionCard(
                    emoji: '📊',
                    title: 'Signos Vitales',
                    sub: 'Captura rápida',
                    onTap: () => context.go('/vitals/000-2204-B'),
                  ),
                  _ActionCard(
                    emoji: '💊',
                    title: 'Medicamentos',
                    sub: 'Check-list turno',
                    onTap: () => context.go('/medications'),
                  ),
                  _ActionCard(
                    emoji: '🛏',
                    title: 'Mis Camas',
                    sub: 'Piso 2',
                    onTap: () => context.go('/patients'),
                  ),
                ],
              ),
              const Gap(14),

              // ── Next task ─────────────────────────────────────────────────
              const SectionHeader('Próxima tarea'),
              GestureDetector(
                onTap: () => context.go('/medications'),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    border: const Border(
                      left: BorderSide(color: AppColors.pink, width: 3),
                    ),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${pendingMed.name} ${pendingMed.dose} · ${pendingMed.route.name.toUpperCase()}',
                            style: AppTextStyles.ui(
                                size: 11, weight: FontWeight.w700),
                          ),
                          Text(
                            '${pendingMed.patientName} — Hab. ${pendingMed.room}',
                            style: AppTextStyles.uiCaption,
                          ),
                        ],
                      ),
                      Text(
                        '${pendingMed.scheduledTime.hour.toString().padLeft(2, '0')}:${pendingMed.scheduledTime.minute.toString().padLeft(2, '0')}',
                        style: AppTextStyles.mono(
                            size: 12, color: AppColors.yellow),
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Quick action card ─────────────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.emoji,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const Gap(4),
            Text(title,
                style:
                    AppTextStyles.ui(size: 11, weight: FontWeight.w700)),
            Text(sub, style: AppTextStyles.uiCaption),
          ],
        ),
      ),
    );
  }
}
