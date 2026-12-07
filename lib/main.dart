import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';

import 'hotel_list_page.dart';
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
      title: 'Graelle Hotel',
      debugShowCheckedModeBanner: false,

      // Light Theme
      theme: FlexColorScheme.light(
        scheme: FlexScheme.money,
        useMaterial3: true,
      ).toTheme,

      darkTheme: FlexColorScheme.dark(
        scheme: FlexScheme.money,
        useMaterial3: true,
      ).toTheme,

      themeMode: ThemeMode.system,

      // Initial Route
      initialRoute: signedIn ? '/home' : '/welcome',

      // App Routes
      routes: {
        '/welcome': (_) => const WelcomePage(),
        '/register': (_) => const RegisterPage(),
        '/login': (_) => const LoginPage(),

        '/home': (context) => HotelListPage(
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
