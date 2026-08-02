import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:new_flutter_test/core/theme/app_theme.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/core/utils/responsive.dart';

/// US 3.2 — Escáner de QR. El contenido del código es el `patientId`, así que
/// al leerlo solo hay que verificar que exista y navegar a su expediente.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  /// Evita procesar la ráfaga de lecturas que emite la cámara por segundo.
  bool _handling = false;

  /// Código ya rechazado: la cámara lo sigue leyendo varias veces por segundo
  /// mientras siga encuadrado, así que se ignora hasta que aparezca otro.
  String? _rejected;
  String? _error;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handling) return;

    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.trim().isNotEmpty, orElse: () => null);
    if (raw == null) return;

    final id = raw.trim();
    if (id == _rejected) return;
    setState(() {
      _handling = true;
      _error = null;
    });

    final patient = await ref.read(patientLookupProvider(id).future);
    if (!mounted) return;

    if (patient == null) {
      setState(() {
        _handling = false;
        _rejected = id;
        _error = 'El código «$id» no corresponde a ningún paciente.';
      });
      return;
    }

    context.go('/patients/$id');
  }

  @override
  Widget build(BuildContext context) {
    final scale = Responsive.scale(context);
    final hPad = Responsive.screenPadding(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 12 * scale, hPad, 8 * scale),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Escanear paciente',
                      style: AppTextStyles.ui(size: 16, weight: FontWeight.w700).scaledBy(scale),
                    ),
                  ),
                  if (_handling)
                    SizedBox(
                      width: 14 * scale,
                      height: 14 * scale,
                      child: const CircularProgressIndicator(strokeWidth: 2, color: AppColors.pink),
                    ),
                ],
              ),
            ),

            // ── Cámara ──────────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        onDetect: _onDetect,
                        errorBuilder: (context, error) => Container(
                          color: AppColors.surface2,
                          alignment: Alignment.center,
                          padding: EdgeInsets.all(16 * scale),
                          child: Text(
                            'No se pudo abrir la cámara.\n${error.errorCode.name}',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.uiCaption.scaledBy(scale),
                          ),
                        ),
                      ),
                      // Marco guía
                      IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 200 * scale,
                            height: 200 * scale,
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.pink, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Pie ─────────────────────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 10 * scale, hPad, 12 * scale),
              child: Column(
                children: [
                  Text(
                    _error ?? 'Apunta al QR de la pulsera o a la pantalla del simulador.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.uiCaption
                        .copyWith(color: _error != null ? AppColors.red : null)
                        .scaledBy(scale),
                  ),
                  Gap(8 * scale),
                  FocusableTap(
                    onTap: () => context.go('/patients'),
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
                        'Buscar en la lista',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.ui(size: 11, color: AppColors.muted).scaledBy(scale),
                      ),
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
