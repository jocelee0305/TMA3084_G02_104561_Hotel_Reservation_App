import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset('assets/images/hotel_room.jpg', fit: BoxFit.cover),

          // Dark green gradient overlay
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.30),
                  const Color(0xFF10251C).withValues(alpha: 0.68),
                  const Color(0xFF10251C).withValues(alpha: 0.90),
                ],
                stops: const [0.0, 0.40, 1.0],
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Hotel icon
                  Image.asset(
                    'assets/images/graelle-logo-A-transparent.png',
                    height: 170,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 34),

                  // Hotel name
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 5,
                    ), // 抵消 letterSpacing 造成的右偏
                    child: Text(
                      'GRAELLE',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 58,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 5,
                        height: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Hotel type
                  Padding(
                    padding: const EdgeInsets.only(left: 3),
                    child: Text(
                      'H O T E L',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.montserrat(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 3,
                        color: const Color(0xFFE6CC93), // 与 Logo 金色一致
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  Container(
                    width: 42,
                    height: 2,
                    color: const Color(0xFFE6CC93),
                  ),

                  const SizedBox(height: 24),

                  // Brand tagline
                  Text(
                    'Where Elegance Meets Tranquility.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 20,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Relax, unwind and discover your perfect getaway.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                      height: 1.6,
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Create account button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/register');
                      },
                      child: const Text(
                        'Create Account',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Login button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.75),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/login');
                      },
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
