// ── Patient status ────────────────────────────────────────────────────────────
enum PatientStatus { critical, attention, stable }

// ── Patient model ─────────────────────────────────────────────────────────────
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

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return name[0];
  }

  String get roomLabel => 'Hab. $room$bed';
}

// ── Vital signs ───────────────────────────────────────────────────────────────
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

  final int heartRate;       // bpm
  final int spo2;            // %
  final int systolic;        // mmHg
  final int diastolic;       // mmHg
  final double temperature;  // °C
  final int respiratoryRate; // resp/min
  final DateTime recordedAt;
}

// ── Medication ────────────────────────────────────────────────────────────────
enum MedRoute { oral, iv, sc }

enum MedStatus { pending, administered, deferred }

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

  Medication copyWith({MedStatus? status}) => Medication(
        id: id,
        name: name,
        dose: dose,
        route: route,
        scheduledTime: scheduledTime,
        patientId: patientId,
        patientName: patientName,
        room: room,
        status: status ?? this.status,
      );
}
