String authErrorMessage(String code) {
  switch (code) {
    case 'weak-password':
      return 'The password is too weak.';
    case 'email-already-in-use':
      return 'An account already exists for that email.';
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email or password is incorrect.';
    case 'user-disabled':
      return 'This account has been disabled. Contact support.';
    case 'operation-not-allowed':
      return 'Email/password sign-in is not enabled. Contact support.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a while and try again.';
    case 'network-request-failed':
      return 'No internet connection.';
    default:
      return 'Something went wrong. Try again.';
  }
}
