import 'package:flutter/material.dart';

/// Tipos de dispositivo soportados por HospitOS.
///
/// La detección se basa en el ancho lógico disponible (dp) y, para
/// distinguir reloj de teléfono, también en la relación de aspecto
/// (los relojes Wear OS son ~1:1, los teléfonos en portrait son mucho
/// más altos que anchos). No todos los dispositivos reportan
/// correctamente su "tipo de plataforma", así que el tamaño/forma de
/// la pantalla es la señal más fiable.
enum DeviceType { watch, mobile, tablet, tv }

class Responsive {
  Responsive._();

  // ── Breakpoints (ancho lógico en dp) ─────────────────────────────────────
  // watchMax cubre Wear OS Small Round (384dp) y Large Round (450dp).
  static const double watchMax = 450;
  static const double mobileMax = 600;  // Teléfono
  static const double tabletMax = 1000; // Tablet / plegable / Android TV chico

  // Un reloj redondo o cuadrado tiene relación de aspecto ≈ 1:1.
  // Esto evita falsos positivos con teléfonos angostos (360-414dp de
  // ancho) que, en portrait, tienen una relación mucho más vertical.
  static const double _squareAspectMin = 0.85;
  static const double _squareAspectMax = 1.15;

  static bool _isSquareish(Size size) {
    if (size.height == 0) return false;
    final aspect = size.width / size.height;
    return aspect >= _squareAspectMin && aspect <= _squareAspectMax;
  }

  static DeviceType deviceTypeOf(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;

    if (width <= watchMax && _isSquareish(size)) return DeviceType.watch;
    if (width <= mobileMax) return DeviceType.mobile;
    if (width <= tabletMax) return DeviceType.tablet;
    return DeviceType.tv;
  }

  static bool isWatch(BuildContext c) => deviceTypeOf(c) == DeviceType.watch;
  static bool isMobile(BuildContext c) => deviceTypeOf(c) == DeviceType.mobile;
  static bool isTablet(BuildContext c) => deviceTypeOf(c) == DeviceType.tablet;
  static bool isTV(BuildContext c) => deviceTypeOf(c) == DeviceType.tv;
  static bool isLarge(BuildContext c) =>
      deviceTypeOf(c) == DeviceType.tablet || isTV(c);

  /// True si el dispositivo es un reloj con pantalla redonda/cuadrada
  /// (la gran mayoría de los Wear OS actuales, incluido Small Round
  /// 384x384). Se usa para aplicar el "safe area" circular: contenido
  /// centrado y con margen extra para que no quede recortado por la
  /// curva del bisel.
  static bool isRoundWatch(BuildContext c) => isWatch(c);

  /// Factor multiplicador para fuentes, iconos y espaciados.
  /// TV se ve típicamente desde 2-3m de distancia → todo debe ser más
  /// grande. El reloj tiene poquísimo espacio → todo más compacto.
  static double scale(BuildContext context) {
    switch (deviceTypeOf(context)) {
      case DeviceType.watch:
        return 0.72;
      case DeviceType.mobile:
        return 1.0;
      case DeviceType.tablet:
        return 1.15;
      case DeviceType.tv:
        return 1.65;
    }
  }

  /// Ancho máximo de contenido.
  /// En reloj redondo: limitamos al ~84% del diámetro y centramos, para
  /// que nada quede recortado bajo la curva del cristal.
  /// En TV/tablet: limitamos y centramos para que las tarjetas no se
  /// estiren de borde a borde en una pantalla grande.
  static double maxContentWidth(BuildContext context) {
    switch (deviceTypeOf(context)) {
      case DeviceType.watch:
        return MediaQuery.sizeOf(context).width * 0.84;
      case DeviceType.mobile:
        return double.infinity;
      case DeviceType.tablet:
        return 760;
      case DeviceType.tv:
        return 1100;
    }
  }

  /// Columnas sugeridas para grids (acciones rápidas, tarjetas, etc.).
  static int gridColumns(BuildContext context, {int mobile = 2}) {
    switch (deviceTypeOf(context)) {
      case DeviceType.watch:
        return 1;
      case DeviceType.mobile:
        return mobile;
      case DeviceType.tablet:
        return mobile + 1;
      case DeviceType.tv:
        return mobile + 2;
    }
  }

  /// Padding horizontal de pantalla según el dispositivo.
  /// En reloj subimos un poco el padding base porque además se le suma
  /// el recorte de maxContentWidth por la curva circular.
  static double screenPadding(BuildContext context) {
    switch (deviceTypeOf(context)) {
      case DeviceType.watch:
        return 10;
      case DeviceType.mobile:
        return 18;
      case DeviceType.tablet:
        return 32;
      case DeviceType.tv:
        return 56;
    }
  }

  /// Padding vertical extra para reloj redondo: como la curva del
  /// cristal también recorta arriba y abajo (no solo a los lados), el
  /// primer y último elemento visible necesitan un poco más de aire
  /// que en un dispositivo rectangular.
  static double roundSafeVerticalPadding(BuildContext context) {
    if (!isRoundWatch(context)) return 0;
    return MediaQuery.sizeOf(context).width * 0.06;
  }
}

/// Escala el tamaño de fuente de un [TextStyle] según el dispositivo.
extension ResponsiveTextStyle on TextStyle {
  TextStyle scaledBy(double factor) =>
      copyWith(fontSize: (fontSize ?? 12) * factor);
}

/// Envuelve el contenido de una pantalla: aplica padding adaptable y,
/// en pantallas grandes (TV/tablet) o en reloj redondo, centra y limita
/// el ancho máximo para que el diseño no se vea "estirado" ni quede
/// recortado por el bisel circular del reloj.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.scrollable = true,
    this.padding,
  });

  final Widget child;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final vPad = Responsive.roundSafeVerticalPadding(context);
    final hPad = padding ??
        EdgeInsets.symmetric(
          horizontal: Responsive.screenPadding(context),
          vertical: vPad,
        );

    Widget content = Padding(padding: hPad, child: child);

    if (Responsive.isLarge(context) || Responsive.isRoundWatch(context)) {
      content = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxWidth: Responsive.maxContentWidth(context)),
          child: content,
        ),
      );
    }

    return scrollable ? SingleChildScrollView(child: content) : content;
  }
}

/// Hace foco-navegable (D-pad / control remoto de TV) cualquier widget
/// táctil existente. En móvil/reloj se comporta como un GestureDetector
/// normal (toque); en TV además dibuja un borde de foco y responde a
/// Enter/Select/Centro del control remoto, sin cambiar el look en las
/// demás plataformas.
class FocusableTap extends StatefulWidget {
  const FocusableTap({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius = 10,
    this.focusColor,
    this.autofocus = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final double borderRadius;
  final Color? focusColor;
  final bool autofocus;

  @override
  State<FocusableTap> createState() => _FocusableTapState();
}

class _FocusableTapState extends State<FocusableTap> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final isTV = Responsive.isTV(context);
    final focusColor =
        widget.focusColor ?? Theme.of(context).colorScheme.primary;

    return FocusableActionDetector(
      autofocus: widget.autofocus,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          widget.onTap();
          return null;
        }),
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: (isTV && _focused) ? focusColor : Colors.transparent,
              width: 3,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}