import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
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

    final scale = Responsive.scale(context);
    final hPad = Responsive.screenPadding(context);
    final isWatch = Responsive.isWatch(context);
    final columns = Responsive.gridColumns(context, mobile: 1);
    final useGrid = columns > 1;

    return Scaffold(
      // US 2.1: admisión express desde cualquier punto del hospital.
      floatingActionButton: isWatch
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.pink,
              foregroundColor: const Color(0xFF141414),
              onPressed: () => context.go('/admission'),
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: Text(
                'Admitir',
                style: AppTextStyles.ui(
                  size: 12,
                  weight: FontWeight.w700,
                  color: const Color(0xFF141414),
                ),
              ),
            ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 16 * scale, hPad, 0),
              child: RichText(
                text: TextSpan(
                  text: isWatch ? 'Pacientes ' : 'Mis Pacientes ',
                  style: AppTextStyles.ui(size: 18, weight: FontWeight.w700).scaledBy(scale),
                  children: [
                    TextSpan(
                      text: '(${patients.length})',
                      style: AppTextStyles.mono(size: 13, color: AppColors.muted).scaledBy(scale),
                    ),
                  ],
                ),
              ),
            ),
            Gap(12 * scale),

            // ── Search bar (oculta en reloj: no cabe un teclado útil) ────────
            if (!isWatch)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 10 * scale),
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: AppColors.muted, size: 16 * scale),
                      Gap(8 * scale),
                      Text('Buscar paciente...', style: AppTextStyles.uiCaption.scaledBy(scale)),
                    ],
                  ),
                ),
              ),
            if (!isWatch) Gap(12 * scale),

            // ── Filter chips ────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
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
            Gap(12 * scale),

            // ── Lista / grid ────────────────────────────────────────────────
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
                  child: useGrid
                      ? GridView.builder(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          itemCount: filtered.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 7,
                            crossAxisSpacing: 7,
                            childAspectRatio: 2.6,
                          ),
                          itemBuilder: (_, i) => _PatientCard(patient: filtered[i]),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => Gap(7 * scale),
                          itemBuilder: (_, i) => _PatientCard(patient: filtered[i]),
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
    final scale = Responsive.scale(context);
    return FocusableTap(
      onTap: () => context.go('/patients/${patient.id}'),
      borderRadius: 10,
      child: Container(
        padding: EdgeInsets.all(12 * scale),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          border: Border.all(color: _borderColor),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        style: AppTextStyles.ui(size: 11, weight: FontWeight.w700).scaledBy(scale),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${patient.roomLabel} · ${patient.diagnoses.join(' · ')}',
                        style: AppTextStyles.uiCaption.scaledBy(scale),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                StatusTag(patient.status),
              ],
            ),
            Gap(5 * scale),
            Row(
              children: [
                Text(
                  '♥ ${v.heartRate} bpm',
                  style: AppTextStyles.mono(
                    size: 11,
                    color: patient.status == PatientStatus.critical
                        ? AppColors.red
                        : AppColors.green,
                  ).scaledBy(scale),
                ),
                Gap(10 * scale),
                Text(
                  'SpO₂ ${v.spo2}%',
                  style: AppTextStyles.mono(
                    size: 11,
                    color: v.spo2 < 90 ? AppColors.red : AppColors.blue,
                  ).scaledBy(scale),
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
  const _FilterChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return FocusableTap(
      onTap: onTap,
      borderRadius: 4,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 4 * scale),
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
          ).scaledBy(scale),
        ),
      ),
    );
  }
}
