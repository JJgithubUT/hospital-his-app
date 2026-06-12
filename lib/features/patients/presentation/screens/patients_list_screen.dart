import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class PatientsListScreen extends ConsumerStatefulWidget {
  const PatientsListScreen({super.key});

  @override
  ConsumerState<PatientsListScreen> createState() => _PatientsListState();
}

class _PatientsListState extends ConsumerState<PatientsListScreen> {
  PatientStatus? _filter; // null = all

  @override
  Widget build(BuildContext context) {
    final patients = ref.watch(patientsProvider);
    final filtered = _filter == null
        ? patients
        : patients.where((p) => p.status == _filter).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Row(
                children: [
                  RichText(
                    text: TextSpan(
                      text: 'Mis Pacientes ',
                      style: AppTextStyles.ui(size: 18, weight: FontWeight.w700),
                      children: [
                        TextSpan(
                          text: '(${patients.length})',
                          style: AppTextStyles.mono(size: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Gap(12),

            // ── Search bar (static) ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.muted, size: 16),
                    const Gap(8),
                    Text('Buscar paciente...', style: AppTextStyles.uiCaption),
                  ],
                ),
              ),
            ),
            const Gap(12),

            // ── Filter chips ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Todos',
                      active: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    const Gap(5),
                    _FilterChip(
                      label: 'Críticos',
                      active: _filter == PatientStatus.critical,
                      onTap: () => setState(() => _filter = PatientStatus.critical),
                    ),
                    const Gap(5),
                    _FilterChip(
                      label: 'Estables',
                      active: _filter == PatientStatus.stable,
                      onTap: () => setState(() => _filter = PatientStatus.stable),
                    ),
                    const Gap(5),
                    _FilterChip(
                      label: 'Atención',
                      active: _filter == PatientStatus.attention,
                      onTap: () => setState(() => _filter = PatientStatus.attention),
                    ),
                  ],
                ),
              ),
            ),
            const Gap(12),

            // ── List ────────────────────────────────────────────────────────
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Gap(7),
                itemBuilder: (_, i) => _PatientCard(patient: filtered[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Patient card ──────────────────────────────────────────────────────────────
class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.patient});
  final Patient patient;

  Color get _borderColor => switch (patient.status) {
        PatientStatus.critical => AppColors.red,
        PatientStatus.attention => AppColors.yellow,
        PatientStatus.stable => AppColors.border,
      };

  @override
  Widget build(BuildContext context) {
    final v = patient.vitals;
    return GestureDetector(
      onTap: () => context.go('/patients/${patient.id}'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          border: Border.all(color: _borderColor),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        style: AppTextStyles.ui(size: 11, weight: FontWeight.w700),
                      ),
                      Text(
                        '${patient.roomLabel} · ${patient.diagnoses.join(' · ')}',
                        style: AppTextStyles.uiCaption,
                      ),
                    ],
                  ),
                ),
                StatusTag(patient.status),
              ],
            ),
            const Gap(5),
            Row(
              children: [
                Text(
                  '♥ ${v.heartRate} bpm',
                  style: AppTextStyles.mono(
                    size: 11,
                    color: patient.status == PatientStatus.critical
                        ? AppColors.red
                        : AppColors.green,
                  ),
                ),
                const Gap(10),
                Text(
                  'SpO₂ ${v.spo2}%',
                  style: AppTextStyles.mono(
                    size: 11,
                    color: v.spo2 < 90 ? AppColors.red : AppColors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter chip ───────────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppColors.pink : AppColors.surface3,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: AppTextStyles.mono(
            size: 9,
            weight: FontWeight.w700,
            color: active ? const Color(0xFF141414) : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
