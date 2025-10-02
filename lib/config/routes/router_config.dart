import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ayurvedic_centre_patients_app/config/routes/route_names.dart';
import 'package:ayurvedic_centre_patients_app/core/common/cubits/auth/auth_cubit.dart';
import 'package:ayurvedic_centre_patients_app/core/injection_container/injection_container.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/presentation/pages/login_page.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/pages/patient_list_page.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/pages/patient_registration_page.dart';

class RouterConfig {
  final authCubit = sl<AuthCubit>();

  // Define public routes that don't require authentication
  static const List<String> publicRoutes = [
    RouteNames.login,
  ];

  GoRouter createRouter() {
    return GoRouter(
      initialLocation: RouteNames.login,
      debugLogDiagnostics: true,
      redirect: _globalRedirect,
      routes: [
        GoRoute(
          path: RouteNames.login,
          name: 'login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: RouteNames.patientList,
          name: 'patientList',
          builder: (context, state) => const PatientListPage(),
        ),
        GoRoute(
          path: RouteNames.patientRegistration,
          name: 'patientRegistration',
          builder: (context, state) => const PatientRegistrationPage(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text('Error: Route not found: ${state.matchedLocation}'),
        ),
      ),
    );
  }

  Future<String?> _globalRedirect(
    BuildContext context,
    GoRouterState state,
  ) async {
    final isAuth = authCubit.state is AuthCubitLoggedIn;
    final location = state.uri.toString();

    // If user is not authenticated and trying to access a protected route
    if (!isAuth && !publicRoutes.contains(location)) {
      return RouteNames.login;
    }

    // If user is authenticated and trying to access login page, redirect to patient list
    if (isAuth && location == RouteNames.login) {
      return RouteNames.patientList;
    }

    // No redirect needed
    return null;
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
