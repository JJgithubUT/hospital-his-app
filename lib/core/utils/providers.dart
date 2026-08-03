import 'dart:math';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:new_flutter_test/core/data/hospital_db.dart';
import 'package:new_flutter_test/core/data/vitals_rules.dart';
import 'package:new_flutter_test/core/utils/models.dart';

// ── Sesión ────────────────────────────────────────────────────────────────────

/// Usuario con sesión iniciada. Es un `ValueNotifier` global (no un provider)
/// porque GoRouter lo consume como `refreshListenable`, fuera del árbol de
/// Riverpod. No hay Firebase Auth: la sesión vive solo en memoria.
final sessionNotifier = ValueNotifier<AppUser?>(null);

final currentUserProvider = Provider<AppUser?>((ref) {
  void onChanged() => ref.invalidateSelf();
  sessionNotifier.addListener(onChanged);
  ref.onDispose(() => sessionNotifier.removeListener(onChanged));
  return sessionNotifier.value;
});

// ── Auth (US 1.1) ─────────────────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

enum AuthStatus { idle, submitting, error, locked }

class AuthState {
  const AuthState({
    this.userCode = '',
    this.pin = '',
    this.status = AuthStatus.idle,
    this.errorMessage,
    this.role,
  });

  final String userCode;
  final String pin;
  final AuthStatus status;
  final String? errorMessage;
  final UserRole? role;

  bool get isAuthenticated => role != null;

  AuthState copyWith({
    String? userCode,
    String? pin,
    AuthStatus? status,
    String? errorMessage,
    bool clearError = false,
    UserRole? role,
  }) => AuthState(
    userCode: userCode ?? this.userCode,
    pin: pin ?? this.pin,
    status: status ?? this.status,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    role: role ?? this.role,
  );
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  static const _maxIntentos = 3;

  void setUserCode(String value) {
    state = state.copyWith(userCode: value.trim(), clearError: true, status: AuthStatus.idle);
  }

  void appendDigit(String d) {
    if (state.pin.length < 6) {
      state = state.copyWith(pin: state.pin + d, clearError: true, status: AuthStatus.idle);
    }
  }

  void backspace() {
    if (state.pin.isNotEmpty) {
      state = state.copyWith(
        pin: state.pin.substring(0, state.pin.length - 1),
        clearError: true,
        status: AuthStatus.idle,
      );
    }
  }

  bool get canSubmit =>
      state.userCode.isNotEmpty &&
      RegExp(r'^\d{6}$').hasMatch(state.pin) &&
      state.status != AuthStatus.submitting;

  /// Personal clínico: busca el código en `/usuarios`, compara el PIN y lleva
  /// el contador de intentos fallidos en el propio nodo del usuario. Bloquea a
  /// los 3 intentos (US 1.1). Toda la validación es del lado del cliente: es un
  /// prototipo de demostración con reglas de RTDB abiertas.
  Future<bool> submit() async {
    if (!canSubmit) return false;
    state = state.copyWith(status: AuthStatus.submitting, clearError: true);

    try {
      final snap = await HospitalDb.usuarios
          .orderByChild('codigo')
          .equalTo(state.userCode.toUpperCase())
          .get();

      final found = asMap(snap.value);
      if (found.isEmpty) return _fail('Código no encontrado.');

      final uid = found.keys.first;
      final data = asMap(found[uid]);
      final user = AppUser.fromMap(uid, data);

      if (!user.active) return _fail('Usuario desactivado.');
      if (user.blocked) return _fail('Usuario bloqueado por intentos fallidos.', locked: true);

      if ('${data['pin']}' != state.pin) {
        final intentos = user.failedAttempts + 1;
        final bloqueado = intentos >= _maxIntentos;
        await HospitalDb.usuarios.child(uid).update({
          'intentosFallidos': intentos,
          'bloqueado': bloqueado,
        });
        return _fail(
          bloqueado
              ? 'Usuario bloqueado tras $_maxIntentos intentos fallidos.'
              : 'PIN incorrecto. Intento $intentos de $_maxIntentos.',
          locked: bloqueado,
        );
      }

      if (user.failedAttempts > 0) {
        await HospitalDb.usuarios.child(uid).update({'intentosFallidos': 0});
      }

      sessionNotifier.value = user;
      state = state.copyWith(status: AuthStatus.idle, role: user.role, pin: '');
      return true;
    } catch (_) {
      return _fail('Error de conexión con la base de datos.');
    }
  }

  /// Gestión (administrador / farmacéutico): correo + contraseña contra el mismo
  /// nodo `/usuarios`.
  Future<bool> submitEmail(String email, String password) async {
    state = state.copyWith(status: AuthStatus.submitting, clearError: true);
    try {
      final snap = await HospitalDb.usuarios
          .orderByChild('email')
          .equalTo(email.trim().toLowerCase())
          .get();

      final found = asMap(snap.value);
      if (found.isEmpty) return _fail('Correo no registrado.');

      final uid = found.keys.first;
      final data = asMap(found[uid]);
      if ('${data['password']}' != password) return _fail('Contraseña incorrecta.');

      final user = AppUser.fromMap(uid, data);
      if (!user.active) return _fail('Usuario desactivado.');

      sessionNotifier.value = user;
      state = state.copyWith(status: AuthStatus.idle, role: user.role);
      return true;
    } catch (_) {
      return _fail('Error de conexión con la base de datos.');
    }
  }

  bool _fail(String message, {bool locked = false}) {
    state = state.copyWith(
      status: locked ? AuthStatus.locked : AuthStatus.error,
      errorMessage: message,
      pin: '',
    );
    return false;
  }

  Future<void> signOut() async {
    sessionNotifier.value = null;
    state = const AuthState();
  }
}

// ── Pacientes (/pacientes) ────────────────────────────────────────────────────

/// Un único listener alimenta lista, dashboard y detalle: los signos vitales
/// van embebidos en cada paciente.
final patientsStreamProvider = StreamProvider<List<Patient>>((ref) {
  return HospitalDb.pacientes.onValue.map(
    (event) =>
        mapChildren(event.snapshot.value, Patient.fromMap)
          ..sort((a, b) => a.room.compareTo(b.room)),
  );
});

/// Vista síncrona para la UI: lista vacía mientras carga.
final patientsProvider = Provider<List<Patient>>((ref) {
  return ref.watch(patientsStreamProvider).value ?? const [];
});

final patientByIdProvider = Provider.family<Patient?, String>((ref, id) {
  final patients = ref.watch(patientsProvider);
  for (final p in patients) {
    if (p.id == id) return p;
  }
  return null;
});

final criticalPatientsProvider = Provider<List<Patient>>((ref) {
  return ref.watch(patientsProvider).where((p) => p.status == PatientStatus.critical).toList();
});

/// Lectura puntual de un paciente. La usan el simulador y el escáner, que
/// necesitan validar un `patientId` antes de que el stream global esté listo
/// (el simulador además corre sin sesión iniciada).
final patientLookupProvider = FutureProvider.family<Patient?, String>((ref, id) async {
  final snap = await HospitalDb.pacientes.child(id.trim()).get();
  if (!snap.exists) return null;
  return Patient.fromMap(id.trim(), asMap(snap.value));
});

// ── Umbrales (/config/umbrales) ───────────────────────────────────────────────
final thresholdsStreamProvider = StreamProvider<Thresholds>((ref) {
  return HospitalDb.umbrales.onValue.map(
    (event) => Thresholds.fromMap(asMap(event.snapshot.value)),
  );
});

final thresholdsProvider = Provider<Thresholds>((ref) {
  return ref.watch(thresholdsStreamProvider).value ?? Thresholds.fallback;
});

// ── Simulador / smartwatch (US 3.1) ───────────────────────────────────────────
final simulatorControllerProvider = Provider<SimulatorController>((ref) {
  return SimulatorController(ref);
});

class SimulatorController {
  SimulatorController(this._ref);
  final Ref _ref;

  /// Inyecta signos vitales para un paciente y deriva el estado y las alertas.
  /// Reemplaza a la Cloud Function del diseño original: evaluar y escribir
  /// ocurre aquí, en el cliente.
  ///
  /// Devuelve las alertas que se dispararon con esta emisión.
  Future<List<AlertDraft>> emit(Patient patient, VitalSigns vitals) async {
    final alerts = evaluateVitals(vitals, _ref.read(thresholdsProvider));
    final status = statusFromAlerts(alerts);

    await HospitalDb.pacientes.child(patient.id).update({
      'signosActuales': vitals.toMap(origen: 'simulador'),
      'estado': patientStatusToDb(status),
    });

    await HospitalDb.historialDe(
      patient.id,
    ).push().set({...vitals.toMap(origen: 'simulador'), 'registradoEn': isoNow()});

    for (final alert in alerts) {
      await HospitalDb.alertas.push().set(alert.toMap(patient));
    }

    return alerts;
  }
}

// ── Órdenes médicas / MAR (/ordenes) ──────────────────────────────────────────
final medicationsStreamProvider = StreamProvider<List<Medication>>((ref) {
  return HospitalDb.ordenes.onValue.map(
    (event) =>
        mapChildren(event.snapshot.value, Medication.fromMap)
          ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime)),
  );
});

final medicationsProvider = Provider<List<Medication>>((ref) {
  return ref.watch(medicationsStreamProvider).value ?? const [];
});

final pendingMedicationsProvider = Provider<List<Medication>>((ref) {
  return ref.watch(medicationsProvider).where((m) => m.status == MedStatus.pending).toList();
});

final medicationsByPatientProvider = Provider.family<List<Medication>, String>((ref, patientId) {
  return ref.watch(medicationsProvider).where((m) => m.patientId == patientId).toList();
});

/// Acciones de escritura sobre `/ordenes` (US 4.2).
final medicationsControllerProvider = Provider<MedicationsController>((ref) {
  return MedicationsController(ref);
});

class MedicationsController {
  MedicationsController(this._ref);
  final Ref _ref;

  /// Marca la dosis como administrada guardando quién y cuándo.
  Future<void> administer(String ordenId) async {
    await HospitalDb.ordenes.child(ordenId).update({
      'estado': medStatusToDb(MedStatus.administered),
      'administradoPor': _ref.read(currentUserProvider)?.id,
      'administradoEn': isoNow(),
    });
  }

  /// El médico receta desde el perfil del paciente. Copia nombre de paciente y
  /// de medicamento en la orden: así el MAR del enfermero se dibuja sin joins.
  Future<void> prescribe({
    required Patient patient,
    required InventoryItem item,
    required String dose,
    required DateTime scheduledAt,
  }) async {
    await HospitalDb.ordenes.push().set({
      'pacienteId': patient.id,
      'pacienteNombre': patient.name.split(' ').first,
      'habitacion': '${patient.room}${patient.bed}',
      'medicamentoId': item.id,
      'medicamento': item.name,
      'dosis': dose,
      'via': item.route.name,
      'horaProgramada': scheduledAt.toIso8601String().split('.').first,
      'estado': medStatusToDb(MedStatus.pending),
      'prescritoPor': _ref.read(currentUserProvider)?.id,
      'prescritoEn': isoNow(),
      'administradoPor': null,
      'administradoEn': null,
    });
  }
}

// ── Inventario de farmacia (/inventario) ──────────────────────────────────────
final inventoryStreamProvider = StreamProvider<List<InventoryItem>>((ref) {
  return HospitalDb.inventario.onValue.map(
    (event) =>
        mapChildren(event.snapshot.value, InventoryItem.fromMap)
          ..sort((a, b) => a.name.compareTo(b.name)),
  );
});

final inventoryProvider = Provider<List<InventoryItem>>((ref) {
  return ref.watch(inventoryStreamProvider).value ?? const [];
});

/// US 4.1 — ajuste de stock desde el estante.
final inventoryControllerProvider = Provider<InventoryController>((ref) {
  return InventoryController(ref);
});

class InventoryController {
  InventoryController(this._ref);
  final Ref _ref;

  /// Transacción para que dos farmacéuticos tocando el mismo ítem no se pisen.
  Future<void> adjustStock(String itemId, int delta) async {
    await HospitalDb.inventario.child(itemId).child('stock').runTransaction((current) {
      final value = current is int ? current : asInt(current);
      return Transaction.success(value + delta < 0 ? 0 : value + delta);
    });
    await HospitalDb.inventario.child(itemId).update({
      'actualizadoEn': isoNow(),
      'actualizadoPor': _ref.read(currentUserProvider)?.id,
    });
  }
}

// ── Alertas (/alertas) ────────────────────────────────────────────────────────
final alertsStreamProvider = StreamProvider<List<ClinicalAlert>>((ref) {
  return HospitalDb.alertas
      .limitToLast(30)
      .onValue
      .map(
        (event) =>
            mapChildren(event.snapshot.value, ClinicalAlert.fromMap)
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );
});

final alertsProvider = Provider<List<ClinicalAlert>>((ref) {
  return ref.watch(alertsStreamProvider).value ?? const [];
});

final activeAlertsProvider = Provider<List<ClinicalAlert>>((ref) {
  return ref.watch(alertsProvider).where((a) => !a.handled).toList();
});

final alertsControllerProvider = Provider<AlertsController>((ref) {
  return AlertsController(ref);
});

class AlertsController {
  AlertsController(this._ref);
  final Ref _ref;

  Future<void> acknowledge(String alertId) async {
    await HospitalDb.alertas.child(alertId).update({
      'atendida': true,
      'atendidaPor': _ref.read(currentUserProvider)?.id,
      'atendidaEn': isoNow(),
    });
  }
}

// ── Usuarios (/usuarios) — US 1.2 ─────────────────────────────────────────────
final usersStreamProvider = StreamProvider<List<AppUser>>((ref) {
  return HospitalDb.usuarios.onValue.map(
    (event) =>
        mapChildren(event.snapshot.value, AppUser.fromMap)
          ..sort((a, b) => a.name.compareTo(b.name)),
  );
});

final usersProvider = Provider<List<AppUser>>((ref) {
  return ref.watch(usersStreamProvider).value ?? const [];
});

final usersControllerProvider = Provider<UsersController>((ref) {
  return UsersController();
});

/// Credenciales recién generadas, para mostrárselas al administrador una vez.
typedef NewCredentials = ({String? code, String? pin, String? email});

class UsersController {
  static const _prefixes = {
    UserRole.medico: 'MED',
    UserRole.enfermero: 'ENF',
    UserRole.administrador: 'ADM',
    UserRole.farmaceutico: 'FAR',
  };

  bool isClinical(UserRole role) => role == UserRole.medico || role == UserRole.enfermero;

  /// Un `push()` basta: sin Firebase Auth no hay riesgo de cerrar la sesión del
  /// administrador, que era el motivo de la Cloud Function del diseño original.
  Future<NewCredentials> create({
    required String name,
    required UserRole role,
    String? email,
    String? password,
  }) async {
    final random = Random();
    final clinical = isClinical(role);

    // Código legible y PIN de 6 dígitos, autogenerados (US 1.2).
    final code = clinical ? '${_prefixes[role]}-${(random.nextInt(900) + 100)}' : null;
    final pin = clinical ? List.generate(6, (_) => random.nextInt(10)).join() : null;

    await HospitalDb.usuarios.push().set({
      'nombre': name,
      'rol': role.name,
      'activo': true,
      if (clinical) ...{'codigo': code, 'pin': pin, 'bloqueado': false, 'intentosFallidos': 0},
      if (!clinical) ...{'email': email?.trim().toLowerCase(), 'password': password},
      'creadoEn': isoNow(),
    });

    return (code: code, pin: pin, email: email);
  }

  Future<void> setActive(String uid, bool active) async {
    await HospitalDb.usuarios.child(uid).update({'activo': active});
  }

  /// Desbloquea a un clínico que agotó sus 3 intentos de PIN.
  Future<void> unblock(String uid) async {
    await HospitalDb.usuarios.child(uid).update({'bloqueado': false, 'intentosFallidos': 0});
  }
}

// ── Admisión de pacientes (US 2.1) ────────────────────────────────────────────
final patientsControllerProvider = Provider<PatientsController>((ref) {
  return PatientsController(ref);
});

class PatientsController {
  PatientsController(this._ref);
  final Ref _ref;

  /// Crea el expediente y devuelve el `patientId`, que es también el contenido
  /// del QR. El ID se arma legible (`204B-517`) para que sirva en pantalla.
  Future<String> admit({
    required String name,
    required int age,
    required String room,
    required String bed,
    required String diagnosis,
  }) async {
    final user = _ref.read(currentUserProvider);
    final id = '$room${bed.toUpperCase()}-${Random().nextInt(900) + 100}';

    await HospitalDb.pacientes.child(id).set({
      'id': id,
      'nombre': name,
      'edad': age,
      'habitacion': room,
      'cama': bed.toUpperCase(),
      'diagnosticos': [diagnosis],
      'estado': patientStatusToDb(PatientStatus.stable),
      'medicoAsignadoId': user?.id,
      'medicoAsignado': user?.name,
      'activo': true,
      // Auditoría: quién creó el expediente (US 2.1).
      'creadoPor': user?.id,
      'creadoEn': isoNow(),
      'signosActuales': {
        'hr': 0,
        'spo2': 0,
        'sistolica': 0,
        'diastolica': 0,
        'temperatura': 0,
        'frecuenciaRespiratoria': 0,
        'actualizadoEn': isoNow(),
        'origen': 'admision',
      },
    });

    return id;
  }
}

// ── Nav shell index ───────────────────────────────────────────────────────────
final shellIndexProvider = StateProvider<int>((_) => 0);
