import 'package:flutter/material.dart';
import '../home_page.dart';

/// Auth Gate - TEMPORARY AUTO-LOGIN FOR DEVELOPMENT
/// Bypasses Firebase Auth to focus on core features:
/// - Cart functionality with Firebase sync
/// - CRUD operations
/// - Camera → Firebase Storage
/// - Hardware features
///
/// TODO: Re-enable Firebase Auth after Console configuration
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Auto-login: Skip authentication, go straight to HomePage
    // This allows development of cart, CRUD, and hardware features
    // without being blocked by Firebase Auth configuration
    return const HomePage();
  }
}
