import 'package:ayurvedic_centre_patients_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ayurvedic_centre_patients_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_list/presentation/bloc/patient_list_bloc.dart';
import 'package:ayurvedic_centre_patients_app/features/patient_registration/presentation/bloc/patient_registration_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ayurvedic_centre_patients_app/core/injection_container/injection_container.dart'
    as di;
import 'package:ayurvedic_centre_patients_app/core/common/cubits/auth/auth_cubit.dart';
import 'package:ayurvedic_centre_patients_app/config/theme/app_theme.dart';
import 'package:ayurvedic_centre_patients_app/config/routes/router_config.dart'
    as app_router;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Initialize dependency injection
  await di.init();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<AuthCubit>()),
        BlocProvider(create: (_) => di.sl<AuthBloc>()),
        BlocProvider(create: (_) => di.sl<PatientListBloc>()),
        BlocProvider(create: (_) => di.sl<PatientRegistrationBloc>()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(AuthFetchLocalUser());
  }

  @override
  Widget build(BuildContext context) {
    final routerConfig = app_router.RouterConfig();

    return MaterialApp.router(
      title: 'Ayurvedic Centre',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: routerConfig.createRouter(),
    );
  }
}
