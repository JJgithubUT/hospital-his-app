import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

/// US 2.1 — Admisión Express. Formulario corto; al guardar, el paciente
/// aparece de inmediato en la lista (el stream de `/pacientes` lo empuja).
class AdmissionScreen extends ConsumerStatefulWidget {
  const AdmissionScreen({super.key});

  @override
  ConsumerState<AdmissionScreen> createState() => _AdmissionScreenState();
}

class _AdmissionScreenState extends ConsumerState<AdmissionScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _room = TextEditingController();
  final _bed = TextEditingController();
  final _diagnosis = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _room.dispose();
    _bed.dispose();
    _diagnosis.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final age = int.tryParse(_age.text.trim());
    if (_name.text.trim().isEmpty ||
        age == null ||
        _room.text.trim().isEmpty ||
        _bed.text.trim().isEmpty) {
      setState(() => _error = 'Nombre, edad, cuarto y cama son obligatorios.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final id = await ref
        .read(patientsControllerProvider)
        .admit(
          name: _name.text.trim(),
          age: age,
          room: _room.text.trim(),
          bed: _bed.text.trim(),
          diagnosis: _diagnosis.text.trim().isEmpty ? 'Sin diagnóstico' : _diagnosis.text.trim(),
        );

    if (!mounted) return;
    context.go('/patients/$id');
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => context.go('/patients'),
          child: const Icon(Icons.arrow_back_ios, size: 18),
        ),
        title: Text(
          'Admisión de paciente',
          style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale),
        ),
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap(16 * scale),
            AppTextField(label: 'Nombre completo', controller: _name, hint: 'Apellidos Nombre'),
            Gap(12 * scale),
            AppTextField(
              label: 'Edad',
              controller: _age,
              hint: '52',
              keyboardType: TextInputType.number,
            ),
            Gap(12 * scale),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: AppTextField(
                    label: 'Cuarto',
                    controller: _room,
                    hint: '204',
                    keyboardType: TextInputType.number,
                  ),
                ),
                Gap(8 * scale),
                Expanded(
                  child: AppTextField(label: 'Cama', controller: _bed, hint: 'B', capitalize: true),
                ),
              ],
            ),
            Gap(12 * scale),
            AppTextField(label: 'Diagnóstico principal', controller: _diagnosis, hint: 'Sepsis'),
            if (_error != null) ...[
              Gap(10 * scale),
              Text(
                _error!,
                style: AppTextStyles.uiCaption.copyWith(color: AppColors.red).scaledBy(scale),
              ),
            ],
            Gap(20 * scale),
            PrimaryButton(
              label: _saving ? 'GUARDANDO…' : 'CREAR EXPEDIENTE',
              onTap: _saving ? () {} : _save,
            ),
            Gap(24 * scale),
          ],
        ),
      ),
    );
  }
}
