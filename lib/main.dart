import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'app_initializer.dart';
import 'sign_in_page.dart';
import 'home_page.dart';
import 'pages/device_capabilities_page.dart';
import 'pages/firebase_cart_page.dart';
import 'auth/auth_gate.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase for Database and Storage (Auth temporarily disabled)
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print('🔥 Firebase initialized (Auth bypassed for development)');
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

  // Existing app initialization
  print('Application: Initializing NutriNet with SQLite database support');
  print('Application: API Service configured for Laravel backend connection');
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
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.black,
        ),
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
