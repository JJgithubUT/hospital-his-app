import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

class MedicationsChecklistScreen extends ConsumerWidget {
  const MedicationsChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meds = ref.watch(medicationsProvider);
    final controller = ref.read(medicationsControllerProvider);
    final administered = meds.where((m) => m.status == MedStatus.administered).length;
    final total = meds.length;
    final progress = total == 0 ? 0.0 : administered / total;
    final scale = Responsive.scale(context);
    final hPad = Responsive.screenPadding(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 16 * scale, hPad, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Medicamentos',
                    style: AppTextStyles.ui(size: 16, weight: FontWeight.w700).scaledBy(scale),
                  ),
                  Text(
                    'Turno 08–16h',
                    style: AppTextStyles.mono(size: 11, color: AppColors.yellow).scaledBy(scale),
                  ),
                ],
              ),
            ),
            Gap(12 * scale),

            // ── Progress ─────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
                  child: Container(
                    padding: EdgeInsets.all(12 * scale),
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Progreso del turno',
                              style: AppTextStyles.uiCaption.scaledBy(scale),
                            ),
                            Text(
                              '$administered / $total',
                              style: AppTextStyles.mono(
                                size: 11,
                                color: AppColors.green,
                              ).scaledBy(scale),
                            ),
                          ],
                        ),
                        Gap(6 * scale),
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
              ),
            ),
            Gap(14 * scale),

            // ── List ─────────────────────────────────────────────────────────
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    itemCount: meds.length,
                    itemBuilder: (_, i) {
                      final med = meds[i];
                      final done = med.status == MedStatus.administered;
                      return Opacity(
                        opacity: done ? 0.5 : 1.0,
                        child: _MedRow(
                          med: med,
                          done: done,
                          onCheck: done ? null : () => controller.administer(med.id),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // ── Actions ─────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 16 * scale),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
                  child: Column(
                    children: [
                      PrimaryButton(
                        label: '✓ CONFIRMAR ADMINISTRACIÓN',
                        onTap: () {},
                        color: AppColors.greenDark,
                      ),
                      Gap(6 * scale),
                      FocusableTap(
                        onTap: () {},
                        borderRadius: 10,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 12 * scale),
                          decoration: BoxDecoration(
                            color: AppColors.surface2,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            'Escanear pulsera QR',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.ui(
                              size: 11,
                              color: AppColors.muted,
                            ).scaledBy(scale),
                          ),
                        ),
                      ),
                    ],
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

// ── Med row ───────────────────────────────────────────────────────────────────
class _MedRow extends StatelessWidget {
  const _MedRow({required this.med, required this.done, this.onCheck});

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
    final scale = Responsive.scale(context);
    final row = Container(
      padding: EdgeInsets.symmetric(vertical: 10 * scale),
      decoration: BoxDecoration(
        border: Border(
          bottom: const BorderSide(color: AppColors.border),
          left: done ? BorderSide.none : const BorderSide(color: AppColors.pink, width: 3),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 10 * scale),
        child: Row(
          children: [
            // Check circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 18 * scale,
              height: 18 * scale,
              decoration: BoxDecoration(
                color: done ? AppColors.green : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: done ? AppColors.green : AppColors.muted, width: 2),
              ),
              child: done
                  ? Icon(Icons.check, size: 10 * scale, color: const Color(0xFF141414))
                  : null,
            ),
            Gap(8 * scale),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${med.name} ${med.dose}',
                    style: AppTextStyles.ui(size: 11, weight: FontWeight.w700).scaledBy(scale),
                  ),
                  Text(
                    '${med.patientName} · ${med.room}',
                    style: AppTextStyles.uiCaption.scaledBy(scale),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MutedTag(_routeLabel),
                Gap(2 * scale),
                Text(
                  '${med.scheduledTime.hour.toString().padLeft(2, '0')}:${med.scheduledTime.minute.toString().padLeft(2, '0')}',
                  style: AppTextStyles.mono(
                    size: 10,
                    color: done ? AppColors.muted : AppColors.yellow,
                  ).scaledBy(scale),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (onCheck == null) return row;
    return FocusableTap(onTap: onCheck!, borderRadius: 0, child: row);
  }
}
