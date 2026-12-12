import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/features/auth/auth_messages.dart';
import 'package:hotel_reservation_app/core/validation/validators.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.auth});

  final FirebaseAuth? auth;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _busy = false;
  String? _error;

  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;

  static const _forest = Color(0xFF78834B);
  static const _errorColor = Color(0xFF8B2525);

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await _auth.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pass.text,
      );

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorMessage(e.code));
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorMessage(''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFC6A76A), width: 1.5),
      ),
      errorStyle: const TextStyle(color: _errorColor),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _errorColor, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    // Move button above keyboard when keyboard is open.
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final keyboardOpen = keyboard > 0;

    final bottomGap = keyboardOpen ? keyboard + 16 : 124.0;

    return Scaffold(
      backgroundColor: _forest,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            // Back button
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),

            // Register form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.12,
                      ),

                      // Title
                      Text(
                        'Create Account',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Join us and start your stay.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: Colors.white70),
                      ),

                      const SizedBox(height: 32),

                      // Email field
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: Colors.black87),
                        cursorColor: _forest,
                        decoration: _fieldDecoration(
                          'Email',
                          Icons.email_outlined,
                        ),
                        validator: validateEmail,
                      ),

                      const SizedBox(height: 16),

                      // Password field
                      TextFormField(
                        controller: _pass,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black87),
                        cursorColor: _forest,
                        decoration: _fieldDecoration(
                          'Password',
                          Icons.lock_outline,
                        ),
                        validator: validatePassword,
                      ),

                      const SizedBox(height: 16),

                      // Confirm password field
                      TextFormField(
                        controller: _confirm,
                        obscureText: true,
                        style: const TextStyle(color: Colors.black87),
                        cursorColor: _forest,
                        decoration: _fieldDecoration(
                          'Confirm Password',
                          Icons.lock_outline,
                        ),
                        validator: (value) =>
                            validateConfirmPassword(_pass.text, value),
                      ),

                      // Firebase error message
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            _error!,
                            style: const TextStyle(color: _errorColor),
                          ),
                        ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // Create Account button
            Padding(
              padding: EdgeInsets.fromLTRB(28, 0, 28, bottomGap),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _busy ? null : _register,
                  child: _busy
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.onPrimary,
                          ),
                        )
                      : const Text('Create Account'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
