import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:new_flutter_test/core/data/vitals_rules.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';
import 'package:new_flutter_test/core/utils/widgets.dart';

/// US 3.1 — Panel del smartwatch simulado. Manipula los signos y los inyecta
/// en RTDB; la evaluación de umbrales y el disparo de alertas ocurren en
/// `SimulatorController.emit`.
class SimulatorPanelScreen extends ConsumerWidget {
  const SimulatorPanelScreen({super.key, required this.patientId});
  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patient = ref.watch(patientLookupProvider(patientId));

    return patient.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => const Scaffold(body: Center(child: Text('No se pudo leer el paciente'))),
      data: (p) {
        if (p == null) {
          return const Scaffold(body: Center(child: Text('Paciente no encontrado')));
        }
        return _Panel(patient: p);
      },
    );
  }
}

class _Panel extends ConsumerStatefulWidget {
  const _Panel({required this.patient});
  final Patient patient;

  @override
  ConsumerState<_Panel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<_Panel> {
  late double _hr;
  late double _spo2;
  late double _systolic;
  late double _diastolic;
  late double _temperature;
  late double _respiratory;

  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // Arranca desde los últimos signos conocidos del paciente.
    final v = widget.patient.vitals;
    _hr = (v.heartRate == 0 ? 75 : v.heartRate).toDouble();
    _spo2 = (v.spo2 == 0 ? 97 : v.spo2).toDouble();
    _systolic = (v.systolic == 0 ? 120 : v.systolic).toDouble();
    _diastolic = (v.diastolic == 0 ? 80 : v.diastolic).toDouble();
    _temperature = v.temperature == 0 ? 36.8 : v.temperature;
    _respiratory = (v.respiratoryRate == 0 ? 16 : v.respiratoryRate).toDouble();
  }

  VitalSigns get _vitals => VitalSigns(
    heartRate: _hr.round(),
    spo2: _spo2.round(),
    systolic: _systolic.round(),
    diastolic: _diastolic.round(),
    temperature: double.parse(_temperature.toStringAsFixed(1)),
    respiratoryRate: _respiratory.round(),
    recordedAt: DateTime.now(),
  );

  Future<void> _emit() async {
    setState(() => _sending = true);
    final alerts = await ref.read(simulatorControllerProvider).emit(widget.patient, _vitals);

    if (!mounted) return;
    setState(() => _sending = false);

    final critical = alerts.any((a) => a.severity == AlertSeverity.critical);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: alerts.isEmpty
            ? AppColors.greenDark
            : (critical ? AppColors.red : AppColors.yellow),
        duration: const Duration(seconds: 3),
        content: Text(
          alerts.isEmpty
              ? 'Signos emitidos · sin alertas'
              : 'Signos emitidos · ${alerts.length} alerta(s): '
                    '${alerts.map((a) => a.message).join(' · ')}',
          style: AppTextStyles.ui(
            size: 12,
            color: critical || alerts.isEmpty ? Colors.white : const Color(0xFF141414),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    final p = widget.patient;
    // Previsualización de lo que pasaría al emitir, con los mismos umbrales.
    final preview = evaluateVitals(_vitals, ref.watch(thresholdsProvider));
    final status = statusFromAlerts(preview);

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => context.go('/simulator'),
          child: const Icon(Icons.arrow_back_ios, size: 18),
        ),
        title: Text(
          'Simulador',
          style: AppTextStyles.ui(size: 15, weight: FontWeight.w700).scaledBy(scale),
        ),
        actions: [Padding(padding: const EdgeInsets.only(right: 16), child: StatusTag(status))],
      ),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap(12 * scale),

            // ── Paciente vinculado + QR (US 3.2: se escanea desde esta pantalla)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12 * scale),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                border: Border.all(color: AppColors.blue),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    p.name,
                    style: AppTextStyles.ui(size: 13, weight: FontWeight.w700).scaledBy(scale),
                  ),
                  Text(
                    '${p.roomLabel} · ${p.age} años',
                    style: AppTextStyles.uiCaption.scaledBy(scale),
                  ),
                  Gap(10 * scale),
                  Container(
                    padding: EdgeInsets.all(8 * scale),
                    color: Colors.white,
                    child: QrImageView(
                      data: p.id,
                      version: QrVersions.auto,
                      size: 128 * scale,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  Gap(6 * scale),
                  Text(
                    p.id,
                    style: AppTextStyles.mono(size: 11, color: AppColors.muted).scaledBy(scale),
                  ),
                ],
              ),
            ),
            Gap(16 * scale),

            const SectionHeader('Signos a emitir'),
            _VitalSlider(
              label: 'Frec. Cardíaca',
              unit: 'bpm',
              value: _hr,
              min: 30,
              max: 180,
              step: 1,
              color: AppColors.pink,
              onChanged: (v) => setState(() => _hr = v),
            ),
            Gap(6 * scale),
            _VitalSlider(
              label: 'SpO₂',
              unit: '%',
              value: _spo2,
              min: 70,
              max: 100,
              step: 1,
              color: AppColors.blue,
              onChanged: (v) => setState(() => _spo2 = v),
            ),
            Gap(6 * scale),
            _VitalSlider(
              label: 'TA sistólica',
              unit: 'mmHg',
              value: _systolic,
              min: 60,
              max: 200,
              step: 1,
              color: AppColors.yellow,
              onChanged: (v) => setState(() => _systolic = v),
            ),
            Gap(6 * scale),
            _VitalSlider(
              label: 'TA diastólica',
              unit: 'mmHg',
              value: _diastolic,
              min: 30,
              max: 130,
              step: 1,
              color: AppColors.yellow,
              onChanged: (v) => setState(() => _diastolic = v),
            ),
            Gap(6 * scale),
            _VitalSlider(
              label: 'Temperatura',
              unit: '°C',
              value: _temperature,
              min: 34,
              max: 42,
              step: 0.1,
              decimals: 1,
              color: AppColors.yellow,
              onChanged: (v) => setState(() => _temperature = v),
            ),
            Gap(6 * scale),
            _VitalSlider(
              label: 'Frec. Respiratoria',
              unit: 'r/min',
              value: _respiratory,
              min: 6,
              max: 40,
              step: 1,
              color: AppColors.white,
              onChanged: (v) => setState(() => _respiratory = v),
            ),
            Gap(12 * scale),

            // ── Previsualización de alertas ────────────────────────────────
            if (preview.isNotEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(10 * scale),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A0808),
                  border: Border.all(color: AppColors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AL EMITIR SE DISPARARÁN ${preview.length} ALERTA(S)',
                      style: AppTextStyles.mono(
                        size: 9,
                        weight: FontWeight.w700,
                        color: AppColors.red,
                      ).scaledBy(scale),
                    ),
                    Gap(4 * scale),
                    for (final a in preview)
                      Text('· ${a.message}', style: AppTextStyles.uiCaption.scaledBy(scale)),
                  ],
                ),
              ),
            if (preview.isNotEmpty) Gap(10 * scale),

            PrimaryButton(
              label: _sending ? 'EMITIENDO…' : 'EMITIR',
              color: AppColors.blue,
              onTap: _sending ? () {} : _emit,
            ),
            Gap(24 * scale),
          ],
        ),
      ),
    );
  }
}

// ── Control de un signo: −  valor  + con slider ───────────────────────────────
class _VitalSlider extends StatelessWidget {
  const _VitalSlider({
    required this.label,
    required this.unit,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.color,
    required this.onChanged,
    this.decimals = 0,
  });

  final String label;
  final String unit;
  final double value;
  final double min;
  final double max;
  final double step;
  final int decimals;
  final Color color;
  final ValueChanged<double> onChanged;

  void _bump(double delta) {
    final next = (value + delta).clamp(min, max);
    onChanged(double.parse(next.toStringAsFixed(decimals)));
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 6 * scale),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: AppTextStyles.uiCaption.scaledBy(scale))),
              _StepButton(icon: Icons.remove, onTap: () => _bump(-step)),
              SizedBox(
                width: 74 * scale,
                child: Text(
                  '${value.toStringAsFixed(decimals)} $unit',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.mono(
                    size: 14,
                    weight: FontWeight.w700,
                    color: color,
                  ).scaledBy(scale),
                ),
              ),
              _StepButton(icon: Icons.add, onTap: () => _bump(step)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              activeTrackColor: color,
              inactiveTrackColor: AppColors.surface3,
              thumbColor: color,
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: ((max - min) / step).round(),
              onChanged: (v) => onChanged(double.parse(v.toStringAsFixed(decimals))),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    return FocusableTap(
      onTap: onTap,
      borderRadius: 6,
      child: Container(
        width: 32 * scale,
        height: 28 * scale,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface3,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16 * scale, color: AppColors.white),
      ),
    );
  }
}
