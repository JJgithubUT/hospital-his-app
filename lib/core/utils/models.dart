import 'package:new_flutter_test/core/data/hospital_db.dart';

// ── Roles ─────────────────────────────────────────────────────────────────────
enum UserRole { medico, enfermero, administrador, farmaceutico }

UserRole? userRoleFromString(String? value) => switch (value) {
  'medico' => UserRole.medico,
  'enfermero' => UserRole.enfermero,
  'administrador' => UserRole.administrador,
  'farmaceutico' => UserRole.farmaceutico,
  _ => null,
};

// ── Usuario (/usuarios/{uid}) ─────────────────────────────────────────────────
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.active,
    this.code,
    this.email,
    this.blocked = false,
    this.failedAttempts = 0,
  });

  final String id;
  final String name;
  final UserRole role;
  final bool active;
  final String? code;
  final String? email;
  final bool blocked;
  final int failedAttempts;

  factory AppUser.fromMap(String id, Map<String, dynamic> m) => AppUser(
    id: id,
    name: '${m['nombre'] ?? ''}',
    role: userRoleFromString('${m['rol']}') ?? UserRole.enfermero,
    active: m['activo'] != false,
    code: m['codigo'] as String?,
    email: m['email'] as String?,
    blocked: m['bloqueado'] == true,
    failedAttempts: asInt(m['intentosFallidos']),
  );

  String get initials {
    final parts = name.replaceAll(RegExp(r'^(Dr\.|Dra\.|Enf\.)\s*'), '').split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isEmpty ? '?' : name[0].toUpperCase();
  }
}

// ── Patient status ────────────────────────────────────────────────────────────
enum PatientStatus { critical, attention, stable }

PatientStatus patientStatusFromDb(Object? value) => switch ('$value') {
  'critico' => PatientStatus.critical,
  'atencion' => PatientStatus.attention,
  _ => PatientStatus.stable,
};

String patientStatusToDb(PatientStatus status) => switch (status) {
  PatientStatus.critical => 'critico',
  PatientStatus.attention => 'atencion',
  PatientStatus.stable => 'estable',
};

// ── Patient (/pacientes/{patientId}) ──────────────────────────────────────────
class Patient {
  const Patient({
    required this.id,
    required this.name,
    required this.room,
    required this.bed,
    required this.age,
    required this.diagnoses,
    required this.status,
    required this.vitals,
    this.assignedDoctor,
  });

  final String id;
  final String name;
  final String room;
  final String bed;
  final int age;
  final List<String> diagnoses;
  final PatientStatus status;
  final VitalSigns vitals;
  final String? assignedDoctor;

  factory Patient.fromMap(String id, Map<String, dynamic> m) => Patient(
    id: id,
    name: '${m['nombre'] ?? ''}',
    room: '${m['habitacion'] ?? ''}',
    bed: '${m['cama'] ?? ''}',
    age: asInt(m['edad']),
    diagnoses: asStringList(m['diagnosticos']),
    status: patientStatusFromDb(m['estado']),
    vitals: VitalSigns.fromMap(asMap(m['signosActuales'])),
    assignedDoctor: m['medicoAsignado'] as String?,
  );

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return name.isEmpty ? '?' : name[0];
  }

  String get roomLabel => 'Hab. $room$bed';
}

// ── Vital signs (/pacientes/{id}/signosActuales, /signosHistorial/{id}/*) ─────
class VitalSigns {
  const VitalSigns({
    required this.heartRate,
    required this.spo2,
    required this.systolic,
    required this.diastolic,
    required this.temperature,
    required this.respiratoryRate,
    required this.recordedAt,
  });

  final int heartRate; // bpm
  final int spo2; // %
  final int systolic; // mmHg
  final int diastolic; // mmHg
  final double temperature; // °C
  final int respiratoryRate; // resp/min
  final DateTime recordedAt;

  factory VitalSigns.fromMap(Map<String, dynamic> m) => VitalSigns(
    heartRate: asInt(m['hr']),
    spo2: asInt(m['spo2']),
    systolic: asInt(m['sistolica']),
    diastolic: asInt(m['diastolica']),
    temperature: asDouble(m['temperatura']),
    respiratoryRate: asInt(m['frecuenciaRespiratoria']),
    recordedAt: asDate(m['actualizadoEn'] ?? m['registradoEn']),
  );

  Map<String, Object?> toMap({String origen = 'app'}) => {
    'hr': heartRate,
    'spo2': spo2,
    'sistolica': systolic,
    'diastolica': diastolic,
    'temperatura': temperature,
    'frecuenciaRespiratoria': respiratoryRate,
    'actualizadoEn': isoNow(),
    'origen': origen,
  };
}

// ── Medication / orden médica (/ordenes/{ordenId}) ────────────────────────────
enum MedRoute { oral, iv, sc }

enum MedStatus { pending, administered, deferred }

MedRoute medRouteFromDb(Object? value) => switch ('$value') {
  'iv' => MedRoute.iv,
  'sc' => MedRoute.sc,
  _ => MedRoute.oral,
};

MedStatus medStatusFromDb(Object? value) => switch ('$value') {
  'administrada' => MedStatus.administered,
  'diferida' => MedStatus.deferred,
  _ => MedStatus.pending,
};

String medStatusToDb(MedStatus status) => switch (status) {
  MedStatus.administered => 'administrada',
  MedStatus.deferred => 'diferida',
  MedStatus.pending => 'pendiente',
};

class Medication {
  const Medication({
    required this.id,
    required this.name,
    required this.dose,
    required this.route,
    required this.scheduledTime,
    required this.patientId,
    required this.patientName,
    required this.room,
    this.status = MedStatus.pending,
    this.administeredBy,
  });

  final String id;
  final String name;
  final String dose;
  final MedRoute route;
  final DateTime scheduledTime;
  final String patientId;
  final String patientName;
  final String room;
  final MedStatus status;
  final String? administeredBy;

  factory Medication.fromMap(String id, Map<String, dynamic> m) => Medication(
    id: id,
    name: '${m['medicamento'] ?? ''}',
    dose: '${m['dosis'] ?? ''}',
    route: medRouteFromDb(m['via']),
    scheduledTime: asDate(m['horaProgramada']),
    patientId: '${m['pacienteId'] ?? ''}',
    patientName: '${m['pacienteNombre'] ?? ''}',
    room: '${m['habitacion'] ?? ''}',
    status: medStatusFromDb(m['estado']),
    administeredBy: m['administradoPor'] as String?,
  );
}

// ── Inventario de farmacia (/inventario/{medId}) ──────────────────────────────
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.presentation,
    required this.suggestedDose,
    required this.route,
    required this.stock,
    required this.minStock,
  });

  final String id;
  final String name;
  final String presentation;
  final String suggestedDose;
  final MedRoute route;
  final int stock;
  final int minStock;

  bool get isLow => stock <= minStock;

  factory InventoryItem.fromMap(String id, Map<String, dynamic> m) => InventoryItem(
    id: id,
    name: '${m['nombre'] ?? ''}',
    presentation: '${m['presentacion'] ?? ''}',
    suggestedDose: '${m['dosisSugerida'] ?? ''}',
    route: medRouteFromDb(m['via']),
    stock: asInt(m['stock']),
    minStock: asInt(m['stockMinimo']),
  );
}

// ── Alerta clínica (/alertas/{alertaId}) ──────────────────────────────────────
enum AlertSeverity { critical, attention }

class ClinicalAlert {
  const ClinicalAlert({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.room,
    required this.type,
    required this.severity,
    required this.message,
    required this.createdAt,
    required this.handled,
  });

  final String id;
  final String patientId;
  final String patientName;
  final String room;
  final String type;
  final AlertSeverity severity;
  final String message;
  final DateTime createdAt;
  final bool handled;

  factory ClinicalAlert.fromMap(String id, Map<String, dynamic> m) => ClinicalAlert(
    id: id,
    patientId: '${m['pacienteId'] ?? ''}',
    patientName: '${m['pacienteNombre'] ?? ''}',
    room: '${m['habitacion'] ?? ''}',
    type: '${m['tipo'] ?? ''}',
    severity: '${m['severidad']}' == 'critica' ? AlertSeverity.critical : AlertSeverity.attention,
    message: '${m['mensaje'] ?? ''}',
    createdAt: asDate(m['creadaEn']),
    handled: m['atendida'] == true,
  );
}
