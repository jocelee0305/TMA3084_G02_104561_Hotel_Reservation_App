import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_form_page.dart';
import 'firebase_options.dart';
import 'login_page.dart';
import 'register_page.dart';
import 'welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const HotelApp());
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final signedIn = FirebaseAuth.instance.currentUser != null;
    return MaterialApp(
      title: 'Hotel Reservation',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF00897B),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F8F7),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      initialRoute: signedIn ? '/home' : '/welcome',
      routes: {
        '/welcome': (_) => const WelcomePage(),
        '/register': (_) => const RegisterPage(),
        '/login': (_) => const LoginPage(),
        '/home': (context) => BookingFormPage(
          onLogout: () async {
            await FirebaseAuth.instance.signOut();
            if (!context.mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/welcome',
              (route) => false,
            );
          },
        ),
      },
    );
  }
}
