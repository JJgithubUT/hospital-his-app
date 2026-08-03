import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

/// US 4.2 — El médico agrega una orden desde el perfil del paciente,
/// eligiendo del inventario de farmacia.
Future<void> showPrescribeSheet(BuildContext context, Patient patient) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _PrescribeSheet(patient: patient),
  );
}

class _PrescribeSheet extends ConsumerStatefulWidget {
  const _PrescribeSheet({required this.patient});
  final Patient patient;

  @override
  ConsumerState<_PrescribeSheet> createState() => _PrescribeSheetState();
}

class _PrescribeSheetState extends ConsumerState<_PrescribeSheet> {
  final _dose = TextEditingController();
  InventoryItem? _selected;
  TimeOfDay _time = TimeOfDay.now();
  bool _saving = false;

  @override
  void dispose() {
    _dose.dispose();
    super.dispose();
  }

  void _select(InventoryItem item) {
    setState(() {
      _selected = item;
      // La dosis sugerida del inventario como punto de partida editable.
      if (_dose.text.isEmpty) _dose.text = item.suggestedDose;
    });
  }

  Future<void> _save() async {
    final item = _selected;
    if (item == null || _dose.text.trim().isEmpty) return;

    setState(() => _saving = true);
    final now = DateTime.now();
    await ref
        .read(medicationsControllerProvider)
        .prescribe(
          patient: widget.patient,
          item: item,
          dose: _dose.text.trim(),
          scheduledAt: DateTime(now.year, now.month, now.day, _time.hour, _time.minute),
        );

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final inventory = ref.watch(inventoryProvider);
    final scale = Responsive.scale(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nueva orden médica',
              style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale),
            ),
            Text(
              '${widget.patient.name} · ${widget.patient.roomLabel}',
              style: AppTextStyles.uiCaption.scaledBy(scale),
            ),
            Gap(14 * scale),

            const SectionHeader('Medicamento'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final item in inventory)
                  FocusableTap(
                    onTap: () => _select(item),
                    borderRadius: 4,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 6 * scale),
                      decoration: BoxDecoration(
                        color: _selected?.id == item.id ? AppColors.pink : AppColors.surface3,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.name,
                        style: AppTextStyles.mono(
                          size: 10,
                          weight: FontWeight.w700,
                          color: _selected?.id == item.id
                              ? const Color(0xFF141414)
                              : AppColors.muted,
                        ).scaledBy(scale),
                      ),
                    ),
                  ),
              ],
            ),
            Gap(14 * scale),

            AppTextField(label: 'Dosis', controller: _dose, hint: '500mg'),
            Gap(12 * scale),

            Text('Hora programada', style: AppTextStyles.uiCaption.scaledBy(scale)),
            Gap(6 * scale),
            FocusableTap(
              onTap: () async {
                final picked = await showTimePicker(context: context, initialTime: _time);
                if (picked != null) setState(() => _time = picked);
              },
              borderRadius: 8,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 12 * scale, horizontal: 12 * scale),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${_time.hour.toString().padLeft(2, '0')}:'
                  '${_time.minute.toString().padLeft(2, '0')}',
                  style: AppTextStyles.mono(
                    size: 14,
                    weight: FontWeight.w700,
                    color: AppColors.yellow,
                  ).scaledBy(scale),
                ),
              ),
            ),
            Gap(18 * scale),
            PrimaryButton(
              label: _saving ? 'GUARDANDO…' : 'AGREGAR ORDEN',
              onTap: _saving || _selected == null ? () {} : _save,
            ),
          ],
        ),
      ),
    );
  }
}
