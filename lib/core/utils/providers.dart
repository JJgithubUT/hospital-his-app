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

    await HospitalDb.historialDe(patient.id).push().set({
      ...vitals.toMap(origen: 'simulador'),
      'registradoEn': isoNow(),
    });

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

// ── Usuarios (/usuarios) — US 1.2 ─────────────────────────────────────────────
final usersStreamProvider = StreamProvider<List<AppUser>>((ref) {
  return HospitalDb.usuarios.onValue.map(
    (event) =>
        mapChildren(event.snapshot.value, AppUser.fromMap)
          ..sort((a, b) => a.name.compareTo(b.name)),
  );
});

// ── Nav shell index ───────────────────────────────────────────────────────────
final shellIndexProvider = StateProvider<int>((_) => 0);
