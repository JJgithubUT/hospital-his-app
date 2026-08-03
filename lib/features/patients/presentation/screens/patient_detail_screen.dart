import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';
import 'package:new_flutter_test/features/medications/presentation/widgets/prescribe_sheet.dart';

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
    final orders = ref.watch(medicationsByPatientProvider(patientId));
    final isDoctor = ref.watch(currentUserProvider)?.role == UserRole.medico;
    final scale = Responsive.scale(context);

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          // `go` y no `pop`: al llegar desde el escáner no hay pila que deshacer.
          onTap: () => context.go('/patients'),
          child: const Icon(Icons.arrow_back_ios, size: 18),
        ),
        title: Text(
          patient.name,
          style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale),
        ),
        actions: [
          // US 2.2: el QR se dibuja a partir del patientId.
          IconButton(
            icon: const Icon(Icons.qr_code_2, size: 20),
            onPressed: () => _showQr(context, patient),
          ),
          Padding(padding: const EdgeInsets.only(right: 16), child: StatusTag(patient.status)),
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
                    child: Text(
                      patient.initials,
                      style: AppTextStyles.mono(size: 14, weight: FontWeight.w700).scaledBy(scale),
                    ),
                  ),
                  Gap(12 * scale),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          patient.name,
                          style: AppTextStyles.ui(
                            size: 13,
                            weight: FontWeight.w700,
                          ).scaledBy(scale),
                        ),
                        Text(
                          '${patient.roomLabel} · ${patient.age} años',
                          style: AppTextStyles.uiCaption.scaledBy(scale),
                        ),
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
            Gap(16 * scale),

            // ── Órdenes médicas del paciente (US 4.2) ───────────────────────
            const SectionHeader('Órdenes médicas'),
            if (orders.isEmpty)
              Text('Sin órdenes registradas', style: AppTextStyles.uiCaption.scaledBy(scale))
            else
              for (final order in orders) ...[_OrderRow(order: order), Gap(6 * scale)],
            Gap(8 * scale),
            if (isDoctor)
              FocusableTap(
                onTap: () => showPrescribeSheet(context, patient),
                borderRadius: 10,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 14 * scale),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.pink),
                  ),
                  child: Text(
                    '+ NUEVA ORDEN MÉDICA',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.ui(size: 12, color: AppColors.pink).scaledBy(scale),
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

// ── QR del paciente (US 2.2) ──────────────────────────────────────────────────
void _showQr(BuildContext context, Patient patient) {
  showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(patient.name, style: AppTextStyles.ui(size: 13, weight: FontWeight.w700)),
            Text(patient.roomLabel, style: AppTextStyles.uiCaption),
            const Gap(14),
            Container(
              padding: const EdgeInsets.all(10),
              color: Colors.white,
              child: QrImageView(
                data: patient.id,
                version: QrVersions.auto,
                size: 180,
                backgroundColor: Colors.white,
              ),
            ),
            const Gap(8),
            Text(patient.id, style: AppTextStyles.mono(size: 12, color: AppColors.muted)),
          ],
        ),
      ),
    ),
  );
}

// ── Fila de orden médica ──────────────────────────────────────────────────────
class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});
  final Medication order;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    final done = order.status == MedStatus.administered;
    return Container(
      padding: EdgeInsets.all(10 * scale),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: done ? AppColors.green : AppColors.yellow, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.name} ${order.dose}',
                  style: AppTextStyles.ui(size: 11, weight: FontWeight.w700).scaledBy(scale),
                ),
                Text(
                  '${order.route.name.toUpperCase()} · '
                  '${order.scheduledTime.hour.toString().padLeft(2, '0')}:'
                  '${order.scheduledTime.minute.toString().padLeft(2, '0')}',
                  style: AppTextStyles.uiCaption.scaledBy(scale),
                ),
              ],
            ),
          ),
          MutedTag(done ? 'ADMINISTRADA' : 'PENDIENTE'),
        ],
      ),
    );
  }
}
