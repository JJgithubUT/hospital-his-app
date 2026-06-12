import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class VitalsCaptureScreen extends ConsumerWidget {
  const VitalsCaptureScreen({super.key, required this.patientId});
  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientByIdProvider(patientId));
    if (patient == null) return const Scaffold();
    final v = patient.vitals;

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back_ios, size: 18),
        ),
        title: Text('Signos Vitales', style: AppTextStyles.ui(size: 15, weight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Patient chip ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.pinkDark,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(patient.initials,
                        style: AppTextStyles.mono(size: 12, weight: FontWeight.w700)),
                  ),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(patient.name,
                            style: AppTextStyles.ui(size: 12, weight: FontWeight.w700)),
                        Text('${patient.roomLabel} · ${patient.age} años',
                            style: AppTextStyles.uiCaption),
                      ],
                    ),
                  ),
                  StatusTag(patient.status),
                ],
              ),
            ),
            const Gap(14),
            Text(
              'CAPTURA DE SIGNOS · 09:42',
              style: AppTextStyles.mono(size: 9, color: AppColors.muted),
            ),
            const Gap(10),

            // ── Vital rows ─────────────────────────────────────────────────
            _VitalRow(
              emoji: '♥',
              label: 'Frec. Cardíaca',
              value: '${v.heartRate}',
              unit: 'bpm',
              color: AppColors.pink,
              alert: v.heartRate > 100,
            ),
            const Gap(6),
            _VitalRow(
              emoji: '🩺',
              label: 'Tensión Arterial',
              value: '${v.systolic}/${v.diastolic}',
              unit: 'mmHg',
              color: AppColors.yellow,
              alert: v.systolic > 140,
            ),
            const Gap(6),
            _VitalRow(
              emoji: '🌡',
              label: 'Temperatura',
              value: '${v.temperature}',
              unit: '°C',
              color: AppColors.yellow,
              alert: v.temperature > 38,
            ),
            const Gap(6),
            _VitalRow(
              emoji: '💨',
              label: 'SpO₂',
              value: '${v.spo2}',
              unit: '%',
              color: v.spo2 < 90 ? AppColors.red : AppColors.blue,
              alert: v.spo2 < 90,
            ),
            const Gap(6),
            _VitalRow(
              emoji: '🫁',
              label: 'Frec. Respiratoria',
              value: '${v.respiratoryRate}',
              unit: 'r/min',
              color: AppColors.white,
              alert: false,
            ),
            const Gap(8),

            // ── Note field (static) ────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nota de enfermería', style: AppTextStyles.uiCaption),
                  const Gap(4),
                  Text(
                    'Paciente con dificultad respiratoria, se notifica a médico de guardia...',
                    style: AppTextStyles.ui(size: 11),
                  ),
                ],
              ),
            ),
            const Gap(10),
            PrimaryButton(
              label: 'REGISTRAR EN EXPEDIENTE',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.greenDark,
                    content: Text(
                      'Signos registrados correctamente',
                      style: AppTextStyles.ui(size: 12, color: Colors.white),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
                context.pop();
              },
            ),
            const Gap(24),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.uiCaption),
                RichText(
                  text: TextSpan(
                    text: value,
                    style: AppTextStyles.mono(
                        size: 18, weight: FontWeight.w700, color: color),
                    children: [
                      TextSpan(
                        text: '  $unit',
                        style: AppTextStyles.mono(size: 9, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (alert)
            Text('↑', style: AppTextStyles.mono(size: 12, color: color)),
        ],
      ),
    );
  }
}
