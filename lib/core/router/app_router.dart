import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:new_flutter_test/features/auth/presentation/screens/login_screen.dart';
import 'package:new_flutter_test/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:new_flutter_test/features/patients/presentation/screens/patients_list_screen.dart';
import 'package:new_flutter_test/features/patients/presentation/screens/patient_detail_screen.dart';
import 'package:new_flutter_test/features/vitals/presentation/screens/vitals_capture_screen.dart';
import 'package:new_flutter_test/features/medications/presentation/screens/medications_checklist_screen.dart';
import 'package:new_flutter_test/features/alerts/presentation/screens/alert_detail_screen.dart';
import 'package:new_flutter_test/features/shell/main_shell.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (_, __) => const LoginScreen(),
    ),
    ShellRoute(
      builder: (_, __, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (_, __) => const DashboardScreen(),
        ),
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
        GoRoute(
          path: '/medications',
          builder: (_, __) => const MedicationsChecklistScreen(),
        ),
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
