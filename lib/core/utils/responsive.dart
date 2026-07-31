import 'package:flutter/material.dart';

/// Tipos de dispositivo soportados por HospitOS.
///
/// La detección se basa en el ancho lógico disponible (dp), que es la
/// señal más fiable entre teléfono, reloj y TV (no todos reportan
/// correctamente su "tipo de plataforma").
enum DeviceType { watch, mobile, tablet, tv }

class Responsive {
  Responsive._();

  // ── Breakpoints (ancho lógico en dp) ─────────────────────────────────────
  static const double watchMax = 300;   // Wear OS / watchOS ≈ 180-260dp
  static const double mobileMax = 600;  // Teléfono
  static const double tabletMax = 1000; // Tablet / plegable / Android TV chico

  static DeviceType deviceTypeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= watchMax) return DeviceType.watch;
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

  /// Ancho máximo de contenido. En TV/tablet centramos y limitamos el
  /// ancho para que las tarjetas no se estiren de borde a borde en una
  /// pantalla de 55".
  static double maxContentWidth(BuildContext context) {
    switch (deviceTypeOf(context)) {
      case DeviceType.watch:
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
  static double screenPadding(BuildContext context) {
    switch (deviceTypeOf(context)) {
      case DeviceType.watch:
        return 8;
      case DeviceType.mobile:
        return 18;
      case DeviceType.tablet:
        return 32;
      case DeviceType.tv:
        return 56;
    }
  }
}

/// Escala el tamaño de fuente de un [TextStyle] según el dispositivo.
extension ResponsiveTextStyle on TextStyle {
  TextStyle scaledBy(double factor) =>
      copyWith(fontSize: (fontSize ?? 12) * factor);
}

/// Envuelve el contenido de una pantalla: aplica padding adaptable y,
/// en pantallas grandes (TV/tablet), centra y limita el ancho máximo
/// para que el diseño no se vea "estirado".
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
    final hPad = padding ??
        EdgeInsets.symmetric(horizontal: Responsive.screenPadding(context));

    Widget content = Padding(padding: hPad, child: child);

    if (Responsive.isLarge(context)) {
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
