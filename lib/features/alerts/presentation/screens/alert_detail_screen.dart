import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class AlertDetailScreen extends ConsumerWidget {
  const AlertDetailScreen({super.key, required this.patientId});
  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientByIdProvider(patientId));
    if (patient == null) return const Scaffold();
    final scale = Responsive.scale(context);
    final hPad = Responsive.screenPadding(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0404),
      body: SafeArea(
        child: Column(
          children: [
            // ── Topbar ─────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12 * scale),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go('/alerts'),
                    child: const Icon(Icons.arrow_back_ios, size: 18, color: AppColors.red),
                  ),
                  Gap(8 * scale),
                  const PulsingDot(color: AppColors.red, size: 10),
                  Gap(6 * scale),
                  Text(
                    'ALERTA CRÍTICA',
                    style: AppTextStyles.mono(
                      size: 11,
                      weight: FontWeight.w700,
                      color: AppColors.red,
                    ).scaledBy(scale),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ResponsiveBody(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Column(
                  children: [
                    // ── Alert icon ──────────────────────────────────────────
                    Text('⚠', style: TextStyle(fontSize: 52 * scale)),
                    Gap(8 * scale),

                    // ── Patient card ────────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14 * scale),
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
                              size: 13,
                              weight: FontWeight.w700,
                            ).scaledBy(scale),
                          ),
                          Gap(2 * scale),
                          Text(patient.name, style: AppTextStyles.uiCaption.scaledBy(scale)),
                          Gap(10 * scale),
                          Text(
                            'SpO₂: ${patient.vitals.spo2}%',
                            style: AppTextStyles.mono(
                              size: 28,
                              weight: FontWeight.w700,
                              color: AppColors.red,
                            ).scaledBy(scale),
                          ),
                          Text(
                            'Por debajo del umbral',
                            style: AppTextStyles.ui(size: 11, color: AppColors.red).scaledBy(scale),
                          ),
                        ],
                      ),
                    ),
                    Gap(16 * scale),

                    // ── All vitals ──────────────────────────────────────────
                    VitalTile(
                      label: 'Frec. Cardíaca',
                      value: '${patient.vitals.heartRate}',
                      unit: 'bpm',
                      color: AppColors.red,
                      accent: AppColors.pink,
                      alert: true,
                    ),
                    Gap(6 * scale),
                    VitalTile(
                      label: 'Tensión Arterial',
                      value: '${patient.vitals.systolic}/${patient.vitals.diastolic}',
                      unit: 'mmHg',
                      color: AppColors.yellow,
                      accent: AppColors.yellow,
                      alert: true,
                    ),
                    Gap(6 * scale),
                    VitalTile(
                      label: 'Temperatura',
                      value: '${patient.vitals.temperature}',
                      unit: '°C',
                      color: AppColors.yellow,
                      accent: AppColors.yellow,
                      alert: true,
                    ),
                    Gap(16 * scale),

                    // ── Action buttons ──────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: FocusableTap(
                            onTap: () => context.go('/vitals/${patient.id}'),
                            borderRadius: 8,
                            autofocus: true,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12 * scale),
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
                                  color: Colors.white,
                                ).scaledBy(scale),
                              ),
                            ),
                          ),
                        ),
                        Gap(8 * scale),
                        Expanded(
                          child: FocusableTap(
                            onTap: () => context.go('/alerts'),
                            borderRadius: 8,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12 * scale),
                              decoration: BoxDecoration(
                                color: AppColors.surface3,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'DIFERIR',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.ui(
                                  size: 11,
                                  color: AppColors.muted,
                                ).scaledBy(scale),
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
