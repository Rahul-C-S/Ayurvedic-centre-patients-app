import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ayurvedic_centre_patients_app/core/injection_container/injection_container.dart'
    as di;
import 'package:ayurvedic_centre_patients_app/config/theme/app_theme.dart';
import 'package:ayurvedic_centre_patients_app/config/routes/router_config.dart'
    as app_router;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Initialize dependency injection
  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Ayurvedic Centre',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: app_router.RouterConfig.router(isLoggedIn: false),
    );
  }
}
