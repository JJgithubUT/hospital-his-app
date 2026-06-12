import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class MedicationsChecklistScreen extends ConsumerWidget {
  const MedicationsChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meds = ref.watch(medicationsProvider);
    final notifier = ref.read(medicationsProvider.notifier);
    final administered = notifier.administeredCount;
    final total = meds.length;
    final progress = administered / total;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Medicamentos',
                      style: AppTextStyles.ui(size: 16, weight: FontWeight.w700)),
                  Text(
                    'Turno 08–16h',
                    style: AppTextStyles.mono(size: 11, color: AppColors.yellow),
                  ),
                ],
              ),
            ),
            const Gap(12),

            // ── Progress ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Progreso del turno',
                            style: AppTextStyles.uiCaption),
                        Text(
                          '$administered / $total',
                          style: AppTextStyles.mono(
                              size: 11, color: AppColors.green),
                        ),
                      ],
                    ),
                    const Gap(6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.surface3,
                        color: AppColors.green,
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Gap(14),

            // ── List ─────────────────────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                itemCount: meds.length,
                itemBuilder: (_, i) {
                  final med = meds[i];
                  final done = med.status == MedStatus.administered;
                  return Opacity(
                    opacity: done ? 0.5 : 1.0,
                    child: _MedRow(
                      med: med,
                      done: done,
                      onCheck: done ? null : () => notifier.administer(med.id),
                    ),
                  );
                },
              ),
            ),

            // ── Actions ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
              child: Column(
                children: [
                  PrimaryButton(
                    label: '✓ CONFIRMAR ADMINISTRACIÓN',
                    onTap: () {},
                    color: AppColors.greenDark,
                  ),
                  const Gap(6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Escanear pulsera QR',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.ui(size: 11, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Med row ───────────────────────────────────────────────────────────────────
class _MedRow extends StatelessWidget {
  const _MedRow({
    required this.med,
    required this.done,
    this.onCheck,
  });

  final Medication med;
  final bool done;
  final VoidCallback? onCheck;

  String get _routeLabel => switch (med.route) {
        MedRoute.oral => 'Oral',
        MedRoute.iv => 'IV',
        MedRoute.sc => 'SC',
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCheck,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: const BorderSide(color: AppColors.border),
            left: done
                ? BorderSide.none
                : const BorderSide(color: AppColors.pink, width: 3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Row(
            children: [
              // Check circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: done ? AppColors.green : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: done ? AppColors.green : AppColors.muted,
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check, size: 10, color: Color(0xFF141414))
                    : null,
              ),
              const Gap(8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${med.name} ${med.dose}',
                      style: AppTextStyles.ui(
                          size: 11, weight: FontWeight.w700),
                    ),
                    Text(
                      '${med.patientName} · ${med.room}',
                      style: AppTextStyles.uiCaption,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MutedTag(_routeLabel),
                  const Gap(2),
                  Text(
                    '${med.scheduledTime.hour.toString().padLeft(2, '0')}:${med.scheduledTime.minute.toString().padLeft(2, '0')}',
                    style: AppTextStyles.mono(
                      size: 10,
                      color: done ? AppColors.muted : AppColors.yellow,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
