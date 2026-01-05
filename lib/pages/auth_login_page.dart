import 'package:flutter/material.dart';
import '../services/auth_service.dart';

/// Firebase Authentication Login/Sign Up Page
/// Demonstrates email & password authentication with Firebase
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();

  String _message = '';
  bool _isLoading = false;
  bool _isSignUp = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ANONYMOUS SIGN IN (Guest Mode)
  Future<void> _handleAnonymousSignIn() async {
    print('👤 Anonymous Login: Starting guest sign in...');
    setState(() => _isLoading = true);

    try {
      print('👤 Anonymous Login: Calling authService.signInAnonymously()...');
      final user = await _authService.signInAnonymously();
      print('👤 Anonymous Login: Success! User UID = ${user?.uid}');

      _showMessage('Welcome, Guest! ✅', Colors.green);

      // AuthGate will automatically redirect to HomePage
      if (mounted) {
        print('👤 Anonymous Login: Navigation handled by AuthGate');
      }
    } catch (e) {
      print('👤 Anonymous Login: Error - $e');
      _showMessage(
        'Guest login failed: ${e.toString().replaceAll('Exception: ', '')} ❌',
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // SIGN UP
  Future<void> _handleSignUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    print('🔐 SignUp: Starting sign up process');
    print('🔐 SignUp: Email = $email');
    print('🔐 SignUp: Password length = ${password.length}');

    if (email.isEmpty || password.isEmpty) {
      print('🔐 SignUp: Validation failed - empty fields');
      _showMessage('Please fill all fields ❌', Colors.red);
      return;
    }

    if (password != confirmPassword) {
      print('🔐 SignUp: Validation failed - passwords do not match');
      _showMessage('Passwords do not match ❌', Colors.red);
      return;
    }

    if (password.length < 6) {
      print(
        '🔐 SignUp: Validation failed - password too short (${password.length} < 6)',
      );
      _showMessage('Password must be at least 6 characters ❌', Colors.red);
      return;
    }

    print('🔐 SignUp: Validation passed, attempting Firebase sign up...');
    setState(() => _isLoading = true);

    try {
      print('🔐 SignUp: Calling authService.signUp()...');
      final user = await _authService.signUp(email, password);
      print('🔐 SignUp: Success! User UID = ${user?.uid}');

      _showMessage('Account created successfully! ✅', Colors.green);

      // Clear fields
      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();

      // Navigate back after success
      if (mounted) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            print('🔐 SignUp: Auto-navigating to home after 2 seconds');
            // Don't navigate - AuthGate will handle it automatically
          }
        });
      }
    } catch (e) {
      print('🔐 SignUp: Error occurred - $e');
      print('🔐 SignUp: Error type = ${e.runtimeType}');
      _showMessage(
        'Sign up failed: ${e.toString().replaceAll('Exception: ', '')} ❌',
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // LOGIN
  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    print('🔓 Login: Starting login process');
    print('🔓 Login: Email = $email');

    if (email.isEmpty || password.isEmpty) {
      print('🔓 Login: Validation failed - empty fields');
      _showMessage('Please fill all fields ❌', Colors.red);
      return;
    }

    print('🔓 Login: Validation passed, attempting Firebase login...');
    setState(() => _isLoading = true);

    try {
      print('🔓 Login: Calling authService.signIn()...');
      final user = await _authService.signIn(email, password);
      print('🔓 Login: Success! User UID = ${user?.uid}');

      _showMessage('Login successful! ✅', Colors.green);

      // Clear fields
      _emailController.clear();
      _passwordController.clear();

      // Navigate back after success
      if (mounted) {
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            print('🔓 Login: AuthGate will automatically navigate to home');
            // Don't navigate - AuthGate will handle it automatically
          }
        });
      }
    } catch (e) {
      print('🔓 Login: Error occurred - $e');
      print('🔓 Login: Error type = ${e.runtimeType}');
      _showMessage(
        'Login failed: ${e.toString().replaceAll('Exception: ', '')} ❌',
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message, Color color) {
    setState(() => _message = message);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSignUp ? 'Create Account' : 'Firebase Login'),
        backgroundColor: const Color.fromRGBO(7, 58, 74, 1),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            const SizedBox(height: 20),
            Icon(
              _isSignUp ? Icons.person_add : Icons.lock,
              size: 64,
              color: const Color.fromRGBO(7, 58, 74, 1),
            ),
            const SizedBox(height: 16),
            Text(
              _isSignUp ? 'Create New Account' : 'Welcome Back',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              _isSignUp
                  ? 'Sign up with Firebase Authentication'
                  : 'Login with your Firebase account',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),

            // Email Field
            TextField(
              controller: _emailController,
              enabled: !_isLoading,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                hintText: 'Enter your email',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 16),

            // Password Field
            TextField(
              controller: _passwordController,
              enabled: !_isLoading,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Enter your password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 16),

            // Confirm Password (only for sign up)
            if (_isSignUp) ...[
              TextField(
                controller: _confirmPasswordController,
                enabled: !_isLoading,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  hintText: 'Re-enter your password',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Message
            if (_message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        _message.contains('✅')
                            ? Colors.green[100]
                            : Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _message.contains('✅') ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Text(
                    _message,
                    style: TextStyle(
                      color: _message.contains('✅') ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            // Submit Button
            ElevatedButton(
              onPressed:
                  _isLoading
                      ? null
                      : (_isSignUp ? _handleSignUp : _handleLogin),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromRGBO(7, 58, 74, 1),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child:
                  _isLoading
                      ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                      : Text(
                        _isSignUp ? 'Create Account' : 'Login',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
            const SizedBox(height: 16),

            // Toggle Sign Up / Login
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isSignUp
                      ? 'Already have an account? '
                      : 'Don\'t have an account? ',
                ),
                TextButton(
                  onPressed:
                      _isLoading
                          ? null
                          : () {
                            setState(() {
                              _isSignUp = !_isSignUp;
                              _message = '';
                              _passwordController.clear();
                              _confirmPasswordController.clear();
                            });
                          },
                  child: Text(
                    _isSignUp ? 'Login' : 'Sign Up',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Divider with "OR"
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey[400])),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('OR', style: TextStyle(color: Colors.grey[600])),
                ),
                Expanded(child: Divider(color: Colors.grey[400])),
              ],
            ),
            const SizedBox(height: 8),

            // Continue as Guest Button
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _handleAnonymousSignIn,
              icon: const Icon(Icons.person_outline),
              label: const Text('Continue as Guest'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: Colors.grey[400]!),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Divider with "OR"
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey[400])),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('OR', style: TextStyle(color: Colors.grey[600])),
                ),
                Expanded(child: Divider(color: Colors.grey[400])),
              ],
            ),
            const SizedBox(height: 8),

            // Continue as Guest Button
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _handleAnonymousSignIn,
              icon: const Icon(Icons.person_outline),
              label: const Text('Continue as Guest'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: Colors.grey[400]!),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Info Card
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'Firebase Authentication',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isSignUp
                          ? 'Create a secure account using your email and password.'
                          : 'Login to your account to access personalized features.',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '🔒 Your data is securely stored in Firebase',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
