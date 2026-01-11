import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'sign_in_page.dart';
import 'home_page.dart';
import 'pages/device_capabilities_page.dart';
import 'pages/firebase_cart_page.dart';
import 'auth/auth_gate.dart';
import 'config/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      Firebase.app();
    }
  } on FirebaseException catch (e) {
    if (e.code == 'duplicate-app') {
      Firebase.app();
    } else {
      rethrow;
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final appState = AppState();
        appState.initialize().then((_) {
          appState.initializeNetworkMonitoring();
        });
        return appState;
      },
      child: MaterialApp(
        title: 'NutriNet',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const AuthGate(),
        routes: {
          '/signin': (context) => const SignInPage(),
          '/home': (context) => const HomePage(),
          '/device-capabilities': (context) => const DeviceCapabilitiesPage(),
          '/firebase-cart': (context) => const FirebaseCartPage(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
