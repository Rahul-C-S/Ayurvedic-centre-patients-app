import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ayurvedic_centre_patients_app/config/routes/route_names.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/presentation/pages/login_page.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/pages/patient_list_page.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/pages/patient_registration_page.dart';

class RouterConfig {
  static GoRouter router({required bool isLoggedIn}) {
    return GoRouter(
      initialLocation: isLoggedIn ? RouteNames.patientList : RouteNames.login,
      routes: [
        GoRoute(
          path: RouteNames.login,
          name: 'login',
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const LoginPage(),
          ),
        ),
        GoRoute(
          path: RouteNames.patientList,
          name: 'patientList',
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const PatientListPage(),
          ),
        ),
        GoRoute(
          path: RouteNames.patientRegistration,
          name: 'patientRegistration',
          pageBuilder: (context, state) => MaterialPage(
            key: state.pageKey,
            child: const PatientRegistrationPage(),
          ),
        ),
      ],
    );
  }
}
