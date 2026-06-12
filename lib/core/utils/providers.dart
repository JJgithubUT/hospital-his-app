import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:new_flutter_test/core/utils/models.dart';
import 'package:new_flutter_test/core/utils/mock_data.dart';

// ── Auth ──────────────────────────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthState {
  const AuthState({this.pin = '', this.role = UserRole.nurse});
  final String pin;
  final UserRole role;
  AuthState copyWith({String? pin, UserRole? role}) =>
      AuthState(pin: pin ?? this.pin, role: role ?? this.role);
}

enum UserRole { doctor, nurse }

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  void selectRole(UserRole role) => state = state.copyWith(role: role);
  void appendDigit(String d) {
    if (state.pin.length < 6) state = state.copyWith(pin: state.pin + d);
  }

  void backspace() {
    if (state.pin.isNotEmpty) {
      state = state.copyWith(pin: state.pin.substring(0, state.pin.length - 1));
    }
  }

  bool get canSubmit => state.pin.length == 6;
}

// ── Patients ──────────────────────────────────────────────────────────────────
final patientsProvider = Provider<List<Patient>>((_) => mockPatients);

final patientByIdProvider = Provider.family<Patient?, String>((ref, id) {
  return ref.watch(patientsProvider).firstWhere(
        (p) => p.id == id,
        orElse: () => mockPatients.first,
      );
});

final criticalPatientsProvider = Provider<List<Patient>>((ref) {
  return ref
      .watch(patientsProvider)
      .where((p) => p.status == PatientStatus.critical)
      .toList();
});

// ── Medications ───────────────────────────────────────────────────────────────
final medicationsProvider =
    StateNotifierProvider<MedicationsNotifier, List<Medication>>((ref) {
  return MedicationsNotifier();
});

class MedicationsNotifier extends StateNotifier<List<Medication>> {
  MedicationsNotifier() : super(mockMedications);

  void administer(String id) {
    state = state.map((m) {
      if (m.id == id) return m.copyWith(status: MedStatus.administered);
      return m;
    }).toList();
  }

  int get administeredCount =>
      state.where((m) => m.status == MedStatus.administered).length;
}

// ── Nav shell index ───────────────────────────────────────────────────────────
final shellIndexProvider = StateProvider<int>((_) => 0);
