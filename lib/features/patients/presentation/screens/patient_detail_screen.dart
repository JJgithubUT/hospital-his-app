import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class PatientDetailScreen extends ConsumerWidget {
  const PatientDetailScreen({super.key, required this.patientId});
  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientByIdProvider(patientId));
    if (patient == null) {
      return const Scaffold(body: Center(child: Text('Paciente no encontrado')));
    }

    final v = patient.vitals;
    final scale = Responsive.scale(context);

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back_ios, size: 18),
        ),
        title: Text(patient.name,
            style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: StatusTag(patient.status),
          )
        ],
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap(18),
            // Patient card
            Container(
              padding: EdgeInsets.all(12 * scale),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44 * scale,
                    height: 44 * scale,
                    decoration: const BoxDecoration(
                      color: AppColors.pinkDark,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(patient.initials,
                        style: AppTextStyles.mono(size: 14, weight: FontWeight.w700)
                            .scaledBy(scale)),
                  ),
                  Gap(12 * scale),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(patient.name,
                            style: AppTextStyles.ui(size: 13, weight: FontWeight.w700)
                                .scaledBy(scale)),
                        Text('${patient.roomLabel} · ${patient.age} años',
                            style: AppTextStyles.uiCaption.scaledBy(scale)),
                        Gap(4 * scale),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            MutedTag(patient.roomLabel),
                            ...patient.diagnoses.map(MutedTag.new),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Gap(16 * scale),

            // Vitals
            const SectionHeader('Signos Vitales'),
            Column(
              children: [
                VitalTile(
                  label: 'Frec. Cardíaca',
                  value: '${v.heartRate}',
                  unit: 'bpm',
                  color: v.heartRate > 100 ? AppColors.red : AppColors.green,
                  accent: AppColors.pink,
                  alert: v.heartRate > 100,
                ),
                const Gap(6),
                VitalTile(
                  label: 'SpO₂',
                  value: '${v.spo2}',
                  unit: '%',
                  color: v.spo2 < 90 ? AppColors.red : AppColors.blue,
                  accent: AppColors.red,
                  alert: v.spo2 < 90,
                ),
                const Gap(6),
                VitalTile(
                  label: 'Tensión Arterial',
                  value: '${v.systolic}/${v.diastolic}',
                  unit: 'mmHg',
                  color: v.systolic > 140 ? AppColors.yellow : AppColors.white,
                  accent: AppColors.yellow,
                  alert: v.systolic > 140,
                ),
                const Gap(6),
                VitalTile(
                  label: 'Temperatura',
                  value: '${v.temperature}',
                  unit: '°C',
                  color: v.temperature > 38 ? AppColors.yellow : AppColors.white,
                  accent: AppColors.yellow,
                  alert: v.temperature > 38,
                ),
                const Gap(6),
                VitalTile(
                  label: 'Frec. Respiratoria',
                  value: '${v.respiratoryRate}',
                  unit: 'r/min',
                  color: AppColors.white,
                  accent: AppColors.border,
                ),
              ],
            ),
            Gap(16 * scale),

            // Actions
            PrimaryButton(
              label: 'REGISTRAR SIGNOS VITALES',
              onTap: () => context.go('/vitals/${patient.id}'),
            ),
            Gap(8 * scale),
            FocusableTap(
              onTap: () => context.go('/medications'),
              borderRadius: 10,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 14 * scale),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'VER MEDICAMENTOS',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.ui(size: 12, color: AppColors.muted).scaledBy(scale),
                ),
              ),
            ),
            Gap(24 * scale),
          ],
        ),
      ),
    );
  }
}
