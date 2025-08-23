import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      print('Starting Firebase signup with email: $email');

      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('User created successfully: ${result.user?.uid}');

      // Update user profile with name
      await result.user?.updateDisplayName('$firstName $lastName');

      // Send email verification
      await result.user?.sendEmailVerification();

      // Mark onboarding as completed for new users
      await completeOnboarding();

      return AuthResult(
        success: true,
        user: result.user,
        message:
            'Account created successfully! Please check your email for verification.',
      );
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      return AuthResult(success: false, message: _getAuthErrorMessage(e));
    } catch (e) {
      print('General error during signup: $e');
      return AuthResult(
        success: false,
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  // Sign in with email and password
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      print('AuthService - Starting email sign in for: $email');

      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('AuthService - Sign in successful for: ${result.user?.email}');
      print('AuthService - User UID: ${result.user?.uid}');

      // Mark onboarding as completed for existing users who haven't completed it
      final hasCompletedOnboarding = await this.hasCompletedOnboarding();
      print('AuthService - Has completed onboarding: $hasCompletedOnboarding');

      if (!hasCompletedOnboarding) {
        await completeOnboarding();
        print('AuthService - Onboarding marked as completed');
      }

      return AuthResult(
        success: true,
        user: result.user,
        message: 'Signed in successfully!',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  // Sign in with Google
  Future<AuthResult> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return AuthResult(success: false, message: 'Google sign-in cancelled');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential result = await _auth.signInWithCredential(
        credential,
      );

      // Mark onboarding as completed for social sign-in users
      if (!await hasCompletedOnboarding()) {
        await completeOnboarding();
      }

      return AuthResult(
        success: true,
        user: result.user,
        message: 'Signed in with Google successfully!',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Google sign-in failed. Please try again.',
      );
    }
  }

  // Sign in with Apple
  Future<AuthResult> signInWithApple() async {
    try {
      // Request credential for the currently signed in Apple account
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // Create an OAuth credential from the Apple credential
      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      // Sign in to Firebase with the Apple credential
      final UserCredential result = await _auth.signInWithCredential(
        oauthCredential,
      );

      // Update display name if available
      if (appleCredential.givenName != null &&
          appleCredential.familyName != null) {
        await result.user?.updateDisplayName(
          '${appleCredential.givenName} ${appleCredential.familyName}',
        );
      }

      // Mark onboarding as completed for Apple sign-in users
      if (!await hasCompletedOnboarding()) {
        await completeOnboarding();
      }

      return AuthResult(
        success: true,
        user: result.user,
        message: 'Signed in with Apple successfully!',
      );
    } on SignInWithAppleAuthorizationException {
      return AuthResult(success: false, message: 'Apple sign-in cancelled');
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Apple sign-in failed. Please try again.',
      );
    }
  }

  // Reset password
  Future<AuthResult> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return AuthResult(
        success: true,
        message: 'Password reset email sent successfully!',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Failed to send password reset email. Please try again.',
      );
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      // Reset onboarding so the onboarding flow can run again after sign out
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('completed_onboarding', false);
      print('AuthService - reset completed_onboarding to false on signOut');
    } catch (e) {
      print('AuthService - failed to reset onboarding flag on signOut: $e');
    }

    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // Delete account
  Future<AuthResult> deleteAccount() async {
    try {
      await currentUser?.delete();
      return AuthResult(success: true, message: 'Account deleted successfully');
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Failed to delete account. Please try again.',
      );
    }
  }

  // Check if user has completed onboarding
  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool('completed_onboarding') ?? false;
    print('AuthService - hasCompletedOnboarding: $completed');
    return completed;
  }

  // Mark onboarding as completed
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('completed_onboarding', true);
    print('AuthService - completeOnboarding: set to true');
  }

  // Private method to get user-friendly error messages
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Please contact support.';
      case 'requires-recent-login':
        return 'Please sign in again to perform this action.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}

// Auth result class to handle responses
class AuthResult {
  final bool success;
  final User? user;
  final String message;

  AuthResult({required this.success, this.user, required this.message});
}
