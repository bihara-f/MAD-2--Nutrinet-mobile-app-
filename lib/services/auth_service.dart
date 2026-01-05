import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

/// Firebase Authentication Service
/// Handles user sign up, login, logout, and user management
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // ANONYMOUS SIGN IN - Quick guest access without credentials
  /// This method signs in the user anonymously.
  /// Perfect for demo/testing and avoids reCAPTCHA configuration issues.
  /// Users can still use all app features with data stored in Firebase.
  Future<User?> signInAnonymously() async {
    try {
      print('👤 Auth Anonymous: Starting anonymous sign in...');

      UserCredential result = await _auth.signInAnonymously();
      User? user = result.user;

      if (user != null) {
        print('👤 Auth Anonymous: Successfully signed in with UID=${user.uid}');

        // Create user record in database
        print('👤 Auth Anonymous: Creating anonymous user record in RTDB...');
        await _createUserInDatabase(user, isAnonymous: true);
        print('👤 Auth Anonymous: User record created successfully');

        return user;
      }

      print('👤 Auth Anonymous: ERROR - user object is null');
      throw Exception('Anonymous sign in returned null');
    } on FirebaseAuthException catch (e) {
      print(
        '👤 Auth Anonymous: FirebaseAuthException - Code: ${e.code}, Message: ${e.message}',
      );
      throw Exception(_getAuthErrorMessage(e.code, e.message));
    } catch (e) {
      print('👤 Auth Anonymous: Unexpected error - $e');
      throw Exception('Anonymous sign in failed: ${e.toString()}');
    }
  }

  // SIGN UP - Create new user account
  Future<User?> signUp(String email, String password) async {
    try {
      print(
        '🔐 Auth SignUp: Starting with email=$email, password length=${password.length}',
      );

      // Validate inputs
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email and password cannot be empty');
      }

      if (!email.contains('@')) {
        throw Exception('Invalid email format');
      }

      print(
        '🔐 Auth SignUp: Calling Firebase createUserWithEmailAndPassword...',
      );

      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        print('🔐 Auth SignUp: Successfully created user with UID=${user.uid}');

        // Step 8: Link user to RTDB
        print('🔐 Auth SignUp: Creating user record in Firebase RTDB...');
        await _createUserInDatabase(user);
        print('🔐 Auth SignUp: User record created in RTDB successfully');

        return user;
      }

      print('🔐 Auth SignUp: ERROR - user object is null after creation');
      throw Exception('User creation returned null');
    } on FirebaseAuthException catch (e) {
      print(
        '🔐 Auth SignUp: FirebaseAuthException - Code: ${e.code}, Message: ${e.message}',
      );
      throw Exception(_getAuthErrorMessage(e.code, e.message));
    } catch (e) {
      print('🔐 Auth SignUp: Unexpected error - $e');
      print('🔐 Auth SignUp: Error type: ${e.runtimeType}');
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  // LOGIN - Authenticate existing user
  Future<User?> signIn(String email, String password) async {
    try {
      print('🔓 Auth SignIn: Starting with email=$email');

      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email and password cannot be empty');
      }

      print('🔓 Auth SignIn: Calling Firebase signInWithEmailAndPassword...');

      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        print(
          '🔓 Auth SignIn: Successfully logged in user with UID=${user.uid}',
        );
        await updateLastLogin();
        return user;
      }

      print('🔓 Auth SignIn: ERROR - user object is null after login');
      throw Exception('Login returned null');
    } on FirebaseAuthException catch (e) {
      print(
        '🔓 Auth SignIn: FirebaseAuthException - Code: ${e.code}, Message: ${e.message}',
      );
      throw Exception(_getAuthErrorMessage(e.code, e.message));
    } catch (e) {
      print('🔓 Auth SignIn: Unexpected error - $e');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // LOGOUT - Sign out current user
  Future<void> signOut() async {
    try {
      print('Auth: User logging out');
      await _auth.signOut();
      print('Auth: User successfully logged out');
    } catch (e) {
      print('Auth Logout Error: $e');
      throw Exception('Logout failed: $e');
    }
  }

  // GET CURRENT USER
  User? get currentUser => _auth.currentUser;

  // CHECK IF USER IS LOGGED IN
  bool get isLoggedIn => _auth.currentUser != null;

  // GET CURRENT USER UID
  String? get currentUserUid => _auth.currentUser?.uid;

  // GET CURRENT USER EMAIL
  String? get currentUserEmail => _auth.currentUser?.email;

  // STEP 8: Create user record in Firebase RTDB
  Future<void> _createUserInDatabase(
    User user, {
    bool isAnonymous = false,
  }) async {
    try {
      DatabaseReference ref = _db.ref('users/${user.uid}');

      await ref.set({
        'uid': user.uid,
        'email': isAnonymous ? 'guest@anonymous.user' : user.email,
        'isAnonymous': isAnonymous,
        'displayName': isAnonymous ? 'Guest User' : null,
        'createdAt': DateTime.now().toIso8601String(),
        'lastLogin': DateTime.now().toIso8601String(),
      });

      print('Auth: User record created in RTDB');
    } catch (e) {
      print('Auth: Error creating user in RTDB: $e');
      // Don't throw - Firebase auth succeeded even if RTDB fails
    }
  }

  // UPDATE LAST LOGIN
  Future<void> updateLastLogin() async {
    try {
      String? uid = currentUserUid;
      if (uid != null) {
        DatabaseReference ref = _db.ref('users/$uid');
        await ref.update({'lastLogin': DateTime.now().toIso8601String()});
        print('Auth: Last login updated');
      }
    } catch (e) {
      print('Auth: Error updating last login: $e');
    }
  }

  // DELETE USER ACCOUNT
  Future<void> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        // Delete from RTDB
        await _db.ref('users/${user.uid}').remove();

        // Delete auth account
        await user.delete();

        print('Auth: User account deleted');
      }
    } catch (e) {
      print('Auth: Error deleting account: $e');
      throw Exception('Failed to delete account: $e');
    }
  }

  // STREAM OF AUTH STATE CHANGES
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // HELPER: Get user-friendly error messages
  String _getAuthErrorMessage(String? errorCode, [String? message]) {
    print('🔐 Auth Error Handler: errorCode=$errorCode, message=$message');

    if (errorCode == null || errorCode.isEmpty) {
      return 'Authentication failed. Please check Firebase Console:\n'
          '1. Enable Email/Password in Authentication → Sign-in Method\n'
          '2. Enable Realtime Database\n'
          'Error details: $message';
    }

    switch (errorCode) {
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'email-already-in-use':
        return 'Email is already registered. Try logging in instead.';
      case 'invalid-email':
        return 'Invalid email address. Please check and try again.';
      case 'user-not-found':
        return 'No user found with this email. Try signing up first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'too-many-requests':
        return 'Too many login attempts. Try again later.';
      case 'account-exists-with-different-credential':
        return 'Account exists with different credentials.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      case 'operation-not-allowed':
        return 'Email/Password authentication is not enabled in Firebase Console.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      default:
        return 'Authentication failed: $errorCode\nDetails: $message';
    }
  }
}
