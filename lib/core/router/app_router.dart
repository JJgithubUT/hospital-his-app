import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/core/utils/providers.dart';
import 'package:new_flutter_test/features/auth/presentation/screens/login_screen.dart';
import 'package:new_flutter_test/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:new_flutter_test/features/patients/presentation/screens/patients_list_screen.dart';
import 'package:new_flutter_test/features/patients/presentation/screens/patient_detail_screen.dart';
import 'package:new_flutter_test/features/vitals/presentation/screens/vitals_capture_screen.dart';
import 'package:new_flutter_test/features/medications/presentation/screens/medications_checklist_screen.dart';
import 'package:new_flutter_test/features/admin/presentation/screens/users_screen.dart';
import 'package:new_flutter_test/features/alerts/presentation/screens/alert_detail_screen.dart';
import 'package:new_flutter_test/features/alerts/presentation/screens/alerts_list_screen.dart';
import 'package:new_flutter_test/features/patients/presentation/screens/admission_screen.dart';
import 'package:new_flutter_test/features/pharmacy/presentation/screens/inventory_screen.dart';
import 'package:new_flutter_test/features/scanner/presentation/screens/scan_screen.dart';
import 'package:new_flutter_test/features/simulator/presentation/screens/simulator_entry_screen.dart';
import 'package:new_flutter_test/features/simulator/presentation/screens/simulator_panel_screen.dart';
import 'package:new_flutter_test/features/shell/main_shell.dart';

/// La sesión vive en `sessionNotifier` (RTDB, sin Firebase Auth). GoRouter la
/// escucha directamente para reevaluar `redirect` al entrar o salir.
final router = GoRouter(
  initialLocation: '/login',
  refreshListenable: sessionNotifier,
  redirect: (context, state) {
    // El Modo Simulador (US 3.1) es un acceso sin autenticación: queda fuera
    // del guardado de sesión.
    if (state.matchedLocation.startsWith('/simulator')) return null;

    final loggedIn = sessionNotifier.value != null;
    final loggingIn = state.matchedLocation == '/login';
    if (!loggedIn && !loggingIn) return '/login';
    if (loggedIn && loggingIn) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/simulator', builder: (_, __) => const SimulatorEntryScreen()),
    GoRoute(
      path: '/simulator/:patientId',
      builder: (context, state) {
        final pid = state.pathParameters['patientId']!;
        return SimulatorPanelScreen(patientId: pid);
      },
    ),
    ShellRoute(
      builder: (_, __, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
        GoRoute(
          path: '/patients',
          builder: (_, __) => const PatientsListScreen(),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                return PatientDetailScreen(patientId: id);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/vitals/:patientId',
          builder: (context, state) {
            final pid = state.pathParameters['patientId']!;
            return VitalsCaptureScreen(patientId: pid);
          },
        ),
        GoRoute(path: '/medications', builder: (_, __) => const MedicationsChecklistScreen()),
        GoRoute(path: '/scan', builder: (_, __) => const ScanScreen()),
        GoRoute(path: '/alerts', builder: (_, __) => const AlertsListScreen()),
        GoRoute(path: '/admission', builder: (_, __) => const AdmissionScreen()),
        GoRoute(path: '/inventory', builder: (_, __) => const InventoryScreen()),
        GoRoute(path: '/users', builder: (_, __) => const UsersScreen()),
        GoRoute(
          path: '/alert/:patientId',
          builder: (context, state) {
            final pid = state.pathParameters['patientId']!;
            return AlertDetailScreen(patientId: pid);
          },
        ),
      ],
    ),
  ],
);
