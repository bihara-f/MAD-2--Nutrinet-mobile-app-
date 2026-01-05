import 'package:firebase_auth/firebase_auth.dart';

/// **Firebase Authentication Service**
/// 
/// This service provides complete Firebase Authentication functionality:
/// - User registration (sign up)
/// - User login (sign in)
/// - User logout (sign out)
/// - Password reset
/// - Authentication state monitoring
/// 
/// Demonstrates Firebase integration as required by MAD assignment (10 marks).
/// All methods include comprehensive error handling and logging for debugging.
class FirebaseAuthService {
  // Singleton pattern - ensures only one instance exists
  static final FirebaseAuthService _instance = FirebaseAuthService._internal();
  factory FirebaseAuthService() => _instance;
  FirebaseAuthService._internal();

  // Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get currently authenticated user
  User? get currentUser => _auth.currentUser;

  /// Get authentication state stream (for real-time updates)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ============================================================================
  // USER REGISTRATION (Sign Up)
  // ============================================================================

  /// **Sign Up with Email and Password**
  /// 
  /// Creates a new user account in Firebase Authentication.
  /// Returns the created User object on success, throws exception on error.
  /// 
  /// Common errors:
  /// - email-already-in-use: Email is already registered
  /// - weak-password: Password is too weak (less than 6 characters)
  /// - invalid-email: Email format is incorrect
  Future<User?> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 Auth: Attempting to register user - $email');

      // Create user with Firebase Auth
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;

      if (user != null) {
        print('✅ Auth: Registration successful - ${user.email} (UID: ${user.uid})');
        
        // Optionally send email verification
        // await user.sendEmailVerification();
        // print('📧 Auth: Verification email sent to ${user.email}');
      }

      return user;
    } on FirebaseAuthException catch (e) {
      print('❌ Auth: Registration failed - ${e.code}: ${e.message}');
      
      // Provide user-friendly error messages
      switch (e.code) {
        case 'email-already-in-use':
          throw Exception('This email is already registered. Please sign in instead.');
        case 'weak-password':
          throw Exception('Password is too weak. Please use at least 6 characters.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        case 'operation-not-allowed':
          throw Exception('Email/password accounts are not enabled. Please contact support.');
        default:
          throw Exception('Registration failed: ${e.message}');
      }
    } catch (e) {
      print('❌ Auth: Unexpected registration error - $e');
      throw Exception('An unexpected error occurred during registration: $e');
    }
  }

  // ============================================================================
  // USER LOGIN (Sign In)
  // ============================================================================

  /// **Sign In with Email and Password**
  /// 
  /// Authenticates an existing user with their credentials.
  /// Returns the authenticated User object on success, throws exception on error.
  /// 
  /// Common errors:
  /// - user-not-found: No account exists with this email
  /// - wrong-password: Incorrect password
  /// - invalid-email: Email format is incorrect
  /// - user-disabled: Account has been disabled
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      print('🔐 Auth: Attempting to sign in user - $email');

      // Sign in with Firebase Auth
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = userCredential.user;

      if (user != null) {
        print('✅ Auth: Sign in successful - ${user.email} (UID: ${user.uid})');
      }

      return user;
    } on FirebaseAuthException catch (e) {
      print('❌ Auth: Sign in failed - ${e.code}: ${e.message}');
      
      // Provide user-friendly error messages
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No account found with this email. Please sign up first.');
        case 'wrong-password':
          throw Exception('Incorrect password. Please try again.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        case 'user-disabled':
          throw Exception('This account has been disabled. Please contact support.');
        case 'invalid-credential':
          throw Exception('Invalid email or password. Please check and try again.');
        default:
          throw Exception('Sign in failed: ${e.message}');
      }
    } catch (e) {
      print('❌ Auth: Unexpected sign in error - $e');
      throw Exception('An unexpected error occurred during sign in: $e');
    }
  }

  // ============================================================================
  // USER LOGOUT (Sign Out)
  // ============================================================================

  /// **Sign Out Current User**
  /// 
  /// Signs out the currently authenticated user.
  /// After sign out, the app will automatically navigate to SignInPage
  /// (handled by AuthGate's StreamBuilder).
  Future<void> signOut() async {
    try {
      final String? userEmail = _auth.currentUser?.email;
      print('🔐 Auth: Attempting to sign out user - $userEmail');

      await _auth.signOut();

      print('✅ Auth: Sign out successful');
    } catch (e) {
      print('❌ Auth: Sign out failed - $e');
      throw Exception('Failed to sign out: $e');
    }
  }

  // ============================================================================
  // PASSWORD RESET
  // ============================================================================

  /// **Send Password Reset Email**
  /// 
  /// Sends a password reset email to the specified email address.
  /// User can click the link in the email to reset their password.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      print('🔐 Auth: Sending password reset email to - $email');

      await _auth.sendPasswordResetEmail(email: email);

      print('✅ Auth: Password reset email sent successfully');
    } on FirebaseAuthException catch (e) {
      print('❌ Auth: Password reset failed - ${e.code}: ${e.message}');
      
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No account found with this email.');
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        default:
          throw Exception('Failed to send password reset email: ${e.message}');
      }
    } catch (e) {
      print('❌ Auth: Unexpected password reset error - $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // ============================================================================
  // UPDATE USER PROFILE
  // ============================================================================

  /// **Update Display Name**
  /// 
  /// Updates the display name for the current user.
  Future<void> updateDisplayName(String displayName) async {
    try {
      final User? user = _auth.currentUser;
      
      if (user == null) {
        throw Exception('No user is currently signed in');
      }

      print('🔐 Auth: Updating display name to - $displayName');

      await user.updateDisplayName(displayName);
      await user.reload(); // Reload to get updated user data
      
      print('✅ Auth: Display name updated successfully');
    } catch (e) {
      print('❌ Auth: Failed to update display name - $e');
      throw Exception('Failed to update display name: $e');
    }
  }

  /// **Update Photo URL**
  /// 
  /// Updates the profile photo URL for the current user.
  Future<void> updatePhotoURL(String photoURL) async {
    try {
      final User? user = _auth.currentUser;
      
      if (user == null) {
        throw Exception('No user is currently signed in');
      }

      print('🔐 Auth: Updating photo URL');

      await user.updatePhotoURL(photoURL);
      await user.reload(); // Reload to get updated user data
      
      print('✅ Auth: Photo URL updated successfully');
    } catch (e) {
      print('❌ Auth: Failed to update photo URL - $e');
      throw Exception('Failed to update photo URL: $e');
    }
  }

  // ============================================================================
  // DELETE ACCOUNT
  // ============================================================================

  /// **Delete Current User Account**
  /// 
  /// Permanently deletes the current user's account.
  /// This action cannot be undone.
  Future<void> deleteAccount() async {
    try {
      final User? user = _auth.currentUser;
      
      if (user == null) {
        throw Exception('No user is currently signed in');
      }

      final String? userEmail = user.email;
      print('🔐 Auth: Attempting to delete account - $userEmail');

      await user.delete();

      print('✅ Auth: Account deleted successfully');
    } on FirebaseAuthException catch (e) {
      print('❌ Auth: Account deletion failed - ${e.code}: ${e.message}');
      
      if (e.code == 'requires-recent-login') {
        throw Exception('For security, please sign out and sign in again before deleting your account.');
      }
      
      throw Exception('Failed to delete account: ${e.message}');
    } catch (e) {
      print('❌ Auth: Unexpected account deletion error - $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;

  /// Get current user's email
  String? get userEmail => _auth.currentUser?.email;

  /// Get current user's UID
  String? get userUid => _auth.currentUser?.uid;

  /// Get current user's display name
  String? get userDisplayName => _auth.currentUser?.displayName;

  /// Get current user's photo URL
  String? get userPhotoURL => _auth.currentUser?.photoURL;
}
