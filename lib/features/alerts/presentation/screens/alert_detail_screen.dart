import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class AlertDetailScreen extends ConsumerWidget {
  const AlertDetailScreen({super.key, required this.patientId});
  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientByIdProvider(patientId));
    if (patient == null) return const Scaffold();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0404),
      body: SafeArea(
        child: Column(
          children: [
            // ── Topbar ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.arrow_back_ios,
                        size: 18, color: AppColors.red),
                  ),
                  const Gap(8),
                  const PulsingDot(color: AppColors.red, size: 10),
                  const Gap(6),
                  Text(
                    'ALERTA CRÍTICA',
                    style: AppTextStyles.mono(
                        size: 11,
                        weight: FontWeight.w700,
                        color: AppColors.red),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    // ── Alert icon ──────────────────────────────────────────
                    const Text('⚠', style: TextStyle(fontSize: 52)),
                    const Gap(8),

                    // ── Patient card ────────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A0808),
                        border: Border.all(color: AppColors.red),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${patient.roomLabel} — CAMA ${patient.bed}',
                            style: AppTextStyles.ui(
                                size: 13, weight: FontWeight.w700),
                          ),
                          const Gap(2),
                          Text(patient.name, style: AppTextStyles.uiCaption),
                          const Gap(10),
                          Text(
                            'SpO₂: ${patient.vitals.spo2}%',
                            style: AppTextStyles.mono(
                                size: 28,
                                weight: FontWeight.w700,
                                color: AppColors.red),
                          ),
                          Text(
                            'Por debajo del umbral',
                            style: AppTextStyles.ui(
                                size: 11, color: AppColors.red),
                          ),
                        ],
                      ),
                    ),
                    const Gap(16),

                    // ── All vitals ──────────────────────────────────────────
                    VitalTile(
                      label: 'Frec. Cardíaca',
                      value: '${patient.vitals.heartRate}',
                      unit: 'bpm',
                      color: AppColors.red,
                      accent: AppColors.pink,
                      alert: true,
                    ),
                    const Gap(6),
                    VitalTile(
                      label: 'Tensión Arterial',
                      value: '${patient.vitals.systolic}/${patient.vitals.diastolic}',
                      unit: 'mmHg',
                      color: AppColors.yellow,
                      accent: AppColors.yellow,
                      alert: true,
                    ),
                    const Gap(6),
                    VitalTile(
                      label: 'Temperatura',
                      value: '${patient.vitals.temperature}',
                      unit: '°C',
                      color: AppColors.yellow,
                      accent: AppColors.yellow,
                      alert: true,
                    ),
                    const Gap(16),

                    // ── Action buttons ──────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.go('/vitals/${patient.id}'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.red,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'ATENDER',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.ui(
                                    size: 11,
                                    weight: FontWeight.w700,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        const Gap(8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.pop(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.surface3,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'DIFERIR',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.ui(
                                    size: 11, color: AppColors.muted),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
