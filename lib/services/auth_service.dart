/// The signed in user, without any Firebase types.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.createdAt,
    this.lastSignInAt,
  });

  final String uid;
  final String email;
  final DateTime? createdAt;
  final DateTime? lastSignInAt;
}

/// A message the screen can show when sign up or sign in fails.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// One contract for sign up, sign in and sign out.
/// The app uses FirebaseAuthService. The tests use a fake.
abstract class AuthService {
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;
  Future<void> register(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
}

/// Turns a Firebase Auth error code into one friendly sentence.
String authErrorMessage(String code) {
  switch (code) {
    case 'weak-password':
      return 'The password is too weak. Use at least 6 characters.';
    case 'email-already-in-use':
      return 'An account already exists for this email.';
    case 'invalid-email':
      return 'The email address is not valid.';
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'Email or password is incorrect.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a moment and try again.';
    case 'network-request-failed':
      return 'No internet connection. Check your network.';
    default:
      return 'Something went wrong. Please try again.';
  }
}
