import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

/// US 3.1 — Entrada al Modo Simulador. No requiere sesión: solo un
/// `patientId` que exista en `/pacientes`.
class SimulatorEntryScreen extends ConsumerStatefulWidget {
  const SimulatorEntryScreen({super.key});

  @override
  ConsumerState<SimulatorEntryScreen> createState() => _SimulatorEntryScreenState();
}

class _SimulatorEntryScreenState extends ConsumerState<SimulatorEntryScreen> {
  final _controller = TextEditingController();
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _enter() async {
    final id = _controller.text.trim();
    if (id.isEmpty) {
      setState(() => _error = 'Escribe un ID de paciente.');
      return;
    }

    setState(() {
      _checking = true;
      _error = null;
    });

    final patient = await ref.read(patientLookupProvider(id).future);
    if (!mounted) return;

    if (patient == null) {
      setState(() {
        _checking = false;
        _error = 'No existe un paciente con el ID «$id».';
      });
      return;
    }

    setState(() => _checking = false);
    context.go('/simulator/$id');
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: Responsive.screenPadding(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Gap(16 * scale),
                  FocusableTap(
                    onTap: () => context.go('/login'),
                    borderRadius: 4,
                    child: Text(
                      '← Volver al acceso',
                      style: AppTextStyles.uiCaption.scaledBy(scale),
                    ),
                  ),
                  Gap(24 * scale),
                  Text(
                    'MODO SIMULADOR',
                    style: AppTextStyles.mono(
                      size: 20,
                      weight: FontWeight.w700,
                      color: AppColors.blue,
                    ).scaledBy(scale),
                  ),
                  Gap(4 * scale),
                  Text(
                    'Este dispositivo actuará como el monitor/smartwatch de un '
                    'paciente. Ingresa su ID para vincularlo.',
                    style: AppTextStyles.uiCaption.scaledBy(scale),
                  ),
                  Gap(24 * scale),
                  Text('ID de paciente', style: AppTextStyles.uiCaption.scaledBy(scale)),
                  Gap(6 * scale),
                  TextField(
                    controller: _controller,
                    enabled: !_checking,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.go,
                    onSubmitted: (_) => _enter(),
                    style: AppTextStyles.mono(
                      size: 14,
                      weight: FontWeight.w700,
                      color: AppColors.white,
                    ).scaledBy(scale),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'EJ. 000-2204-B',
                      hintStyle: AppTextStyles.mono(
                        size: 13,
                        color: AppColors.muted,
                      ).scaledBy(scale),
                      filled: true,
                      fillColor: AppColors.surface2,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12 * scale,
                        vertical: 14 * scale,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.blue),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    Gap(8 * scale),
                    Text(
                      _error!,
                      style: AppTextStyles.uiCaption.copyWith(color: AppColors.red).scaledBy(scale),
                    ),
                  ],
                  Gap(16 * scale),
                  PrimaryButton(
                    label: _checking ? 'VERIFICANDO…' : 'VINCULAR DISPOSITIVO',
                    color: AppColors.blue,
                    onTap: _checking ? () {} : _enter,
                  ),
                  Gap(24 * scale),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
