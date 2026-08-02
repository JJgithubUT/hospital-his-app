import 'package:new_flutter_test/core/data/hospital_db.dart';
import 'package:new_flutter_test/core/utils/models.dart';

/// Regla de un signo vital tal como vive en `/config/umbrales/{signo}`.
///
/// Cualquiera de los cuatro límites puede faltar: `spo2` solo tiene mínimos,
/// `temperatura` solo máximos.
class VitalRule {
  const VitalRule({
    this.criticalBelow,
    this.criticalAbove,
    this.attentionBelow,
    this.attentionAbove,
  });

  final num? criticalBelow;
  final num? criticalAbove;
  final num? attentionBelow;
  final num? attentionAbove;

  factory VitalRule.fromMap(Map<String, dynamic> m) => VitalRule(
    criticalBelow: m['criticoMenorQue'] as num?,
    criticalAbove: m['criticoMayorQue'] as num?,
    attentionBelow: m['atencionMenorQue'] as num?,
    attentionAbove: m['atencionMayorQue'] as num?,
  );

  /// `null` = dentro de rango.
  AlertSeverity? evaluate(num value) {
    if (criticalBelow != null && value < criticalBelow!) return AlertSeverity.critical;
    if (criticalAbove != null && value > criticalAbove!) return AlertSeverity.critical;
    if (attentionBelow != null && value < attentionBelow!) return AlertSeverity.attention;
    if (attentionAbove != null && value > attentionAbove!) return AlertSeverity.attention;
    return null;
  }

  /// Texto del límite que se cruzó, para el mensaje de la alerta.
  String limitLabel(AlertSeverity severity, num value) {
    final below = severity == AlertSeverity.critical ? criticalBelow : attentionBelow;
    final above = severity == AlertSeverity.critical ? criticalAbove : attentionAbove;
    if (below != null && value < below) return '< $below';
    if (above != null && value > above) return '> $above';
    return '';
  }
}

/// Umbrales completos (`/config/umbrales`). Si el nodo no existe se usan los
/// valores por defecto para que la demo nunca se quede sin reglas.
class Thresholds {
  const Thresholds(this.rules);

  final Map<String, VitalRule> rules;

  static const _defaults = Thresholds({
    'spo2': VitalRule(criticalBelow: 90, attentionBelow: 94),
    'hr': VitalRule(criticalBelow: 45, criticalAbove: 120, attentionBelow: 55, attentionAbove: 100),
    'temperatura': VitalRule(criticalAbove: 39.0, attentionAbove: 37.8),
    'sistolica': VitalRule(criticalBelow: 85, criticalAbove: 160, attentionAbove: 140),
    'frecuenciaRespiratoria': VitalRule(criticalAbove: 28, attentionAbove: 22),
  });

  factory Thresholds.fromMap(Map<String, dynamic> m) {
    if (m.isEmpty) return _defaults;
    return Thresholds({
      for (final entry in m.entries)
        if (entry.value is Map) entry.key: VitalRule.fromMap(asMap(entry.value)),
    });
  }

  static Thresholds get fallback => _defaults;

  VitalRule? operator [](String key) => rules[key];
}

/// Alerta a punto de escribirse en `/alertas`.
class AlertDraft {
  const AlertDraft({
    required this.type,
    required this.severity,
    required this.value,
    required this.message,
  });

  final String type;
  final AlertSeverity severity;
  final num value;
  final String message;

  Map<String, Object?> toMap(Patient patient, {String createdBy = 'simulador'}) => {
    'pacienteId': patient.id,
    'pacienteNombre': patient.name,
    'habitacion': '${patient.room}${patient.bed}',
    'tipo': type,
    'severidad': severity == AlertSeverity.critical ? 'critica' : 'atencion',
    'valor': value,
    'mensaje': message,
    'creadaEn': isoNow(),
    'creadaPor': createdBy,
    'atendida': false,
    'atendidaPor': null,
    'atendidaEn': null,
  };
}

const _labels = {
  'spo2': ('SpO₂', '%'),
  'hr': ('FC', 'lpm'),
  'temperatura': ('Temp.', '°C'),
  'sistolica': ('TA sistólica', 'mmHg'),
  'frecuenciaRespiratoria': ('FR', 'r/min'),
};

/// Evalúa unos signos contra los umbrales. Esta es la lógica que en el diseño
/// original vivía en Cloud Functions (US 5.1); aquí la ejecuta el simulador
/// justo antes de escribir.
List<AlertDraft> evaluateVitals(VitalSigns v, Thresholds t) {
  final readings = <String, num>{
    'spo2': v.spo2,
    'hr': v.heartRate,
    'temperatura': v.temperature,
    'sistolica': v.systolic,
    'frecuenciaRespiratoria': v.respiratoryRate,
  };

  final drafts = <AlertDraft>[];
  readings.forEach((key, value) {
    final rule = t[key];
    if (rule == null) return;
    final severity = rule.evaluate(value);
    if (severity == null) return;

    final (label, unit) = _labels[key] ?? (key, '');
    final limit = rule.limitLabel(severity, value);
    drafts.add(
      AlertDraft(
        type: key,
        severity: severity,
        value: value,
        message: '$label $value $unit (umbral $limit)',
      ),
    );
  });
  return drafts;
}

/// Estado del paciente derivado de las alertas encontradas.
PatientStatus statusFromAlerts(List<AlertDraft> alerts) {
  if (alerts.any((a) => a.severity == AlertSeverity.critical)) return PatientStatus.critical;
  if (alerts.isNotEmpty) return PatientStatus.attention;
  return PatientStatus.stable;
}
