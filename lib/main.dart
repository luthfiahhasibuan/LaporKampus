import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';

import 'data/dummy_data.dart';
import 'firebase_options.dart';
import 'models/app_routes.dart';
import 'providers/report_provider.dart';
import 'repositories/auth_repository.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Pulihkan sesi login (Firebase menyimpannya sendiri di perangkat).
  currentUser = await AuthRepository().restoreSession();

  final user = currentUser;
  final startRoute = user == null
      ? AppRoutes.signIn
      : (user.isAdmin ? AppRoutes.adminMain : AppRoutes.main);

  runApp(LaporKampusApp(initialRoute: startRoute));
  FlutterNativeSplash.remove();
}

class LaporKampusApp extends StatelessWidget {
  const LaporKampusApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = ReportProvider();
        final user = currentUser;
        if (user != null) provider.start(user); // pengguna hasil pemulihan sesi
        return provider;
      },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Lapor Kampus',
        theme: AppTheme.light,
        initialRoute: initialRoute,
        routes: AppRoutes.routes,
      ),
    );
  }
}
