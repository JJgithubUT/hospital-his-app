import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class VitalsCaptureScreen extends ConsumerWidget {
  const VitalsCaptureScreen({super.key, required this.patientId});
  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientByIdProvider(patientId));
    if (patient == null) return const Scaffold();
    final v = patient.vitals;
    final scale = Responsive.scale(context);

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back_ios, size: 18),
        ),
        title: Text(
          'Signos Vitales',
          style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale),
        ),
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap(18),
            // ── Patient chip ───────────────────────────────────────────────
            Container(
              padding: EdgeInsets.all(10 * scale),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36 * scale,
                    height: 36 * scale,
                    decoration: const BoxDecoration(
                      color: AppColors.pinkDark,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      patient.initials,
                      style: AppTextStyles.mono(size: 12, weight: FontWeight.w700).scaledBy(scale),
                    ),
                  ),
                  Gap(10 * scale),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.name,
                          style: AppTextStyles.ui(
                            size: 12,
                            weight: FontWeight.w700,
                          ).scaledBy(scale),
                        ),
                        Text(
                          '${patient.roomLabel} · ${patient.age} años',
                          style: AppTextStyles.uiCaption.scaledBy(scale),
                        ),
                      ],
                    ),
                  ),
                  StatusTag(patient.status),
                ],
              ),
            ),
            Gap(14 * scale),
            Text(
              'CAPTURA DE SIGNOS · 09:42',
              style: AppTextStyles.mono(size: 9, color: AppColors.muted).scaledBy(scale),
            ),
            Gap(10 * scale),

            // ── Vital rows ─────────────────────────────────────────────────
            _VitalRow(
              emoji: '♥',
              label: 'Frec. Cardíaca',
              value: '${v.heartRate}',
              unit: 'bpm',
              color: AppColors.pink,
              alert: v.heartRate > 100,
            ),
            Gap(6 * scale),
            _VitalRow(
              emoji: '🩺',
              label: 'Tensión Arterial',
              value: '${v.systolic}/${v.diastolic}',
              unit: 'mmHg',
              color: AppColors.yellow,
              alert: v.systolic > 140,
            ),
            Gap(6 * scale),
            _VitalRow(
              emoji: '🌡',
              label: 'Temperatura',
              value: '${v.temperature}',
              unit: '°C',
              color: AppColors.yellow,
              alert: v.temperature > 38,
            ),
            Gap(6 * scale),
            _VitalRow(
              emoji: '💨',
              label: 'SpO₂',
              value: '${v.spo2}',
              unit: '%',
              color: v.spo2 < 90 ? AppColors.red : AppColors.blue,
              alert: v.spo2 < 90,
            ),
            Gap(6 * scale),
            _VitalRow(
              emoji: '🫁',
              label: 'Frec. Respiratoria',
              value: '${v.respiratoryRate}',
              unit: 'r/min',
              color: AppColors.white,
              alert: false,
            ),
            Gap(8 * scale),

            // ── Note field (static) ────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12 * scale),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nota de enfermería', style: AppTextStyles.uiCaption.scaledBy(scale)),
                  Gap(4 * scale),
                  Text(
                    'Paciente con dificultad respiratoria, se notifica a médico de guardia...',
                    style: AppTextStyles.ui(size: 11).scaledBy(scale),
                  ),
                ],
              ),
            ),
            Gap(10 * scale),
            PrimaryButton(
              label: 'REGISTRAR EN EXPEDIENTE',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.greenDark,
                    content: Text(
                      'Signos registrados correctamente',
                      style: AppTextStyles.ui(size: 12, color: Colors.white).scaledBy(scale),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
                context.pop();
              },
            ),
            Gap(24 * scale),
          ],
        ),
      ),
    );
  }
}

// ── Vital row ─────────────────────────────────────────────────────────────────
class _VitalRow extends StatelessWidget {
  const _VitalRow({
    required this.emoji,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.alert,
  });

  final String emoji;
  final String label;
  final String value;
  final String unit;
  final Color color;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(
        children: [
          Text(emoji, style: TextStyle(fontSize: 18 * scale)),
          Gap(10 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.uiCaption.scaledBy(scale)),
                RichText(
                  text: TextSpan(
                    text: value,
                    style: AppTextStyles.mono(
                      size: 18,
                      weight: FontWeight.w700,
                      color: color,
                    ).scaledBy(scale),
                    children: [
                      TextSpan(
                        text: '  $unit',
                        style: AppTextStyles.mono(size: 9, color: AppColors.muted).scaledBy(scale),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (alert) Text('↑', style: AppTextStyles.mono(size: 12, color: color).scaledBy(scale)),
        ],
      ),
    );
  }
}
