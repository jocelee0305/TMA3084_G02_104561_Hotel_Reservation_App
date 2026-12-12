import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/core/firebase/firebase_options.dart';

import 'package:hotel_reservation_app/features/auth/login_page.dart';
import 'package:hotel_reservation_app/app/main_shell.dart';
import 'package:hotel_reservation_app/features/auth/register_page.dart';
import 'package:hotel_reservation_app/features/auth/welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    providerAndroid: AndroidDebugProvider(),
  );

  runApp(const HotelApp());
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final signedIn = FirebaseAuth.instance.currentUser != null;

    return MaterialApp(
      title: 'Verda',
      debugShowCheckedModeBanner: false,
      theme: FlexColorScheme.light(
        scheme: FlexScheme.tealM3,
        useMaterial3: true,
      ).toTheme,
      darkTheme: FlexColorScheme.dark(
        scheme: FlexScheme.tealM3,
        useMaterial3: true,
      ).toTheme,
      themeMode: ThemeMode.system,
      initialRoute: signedIn ? '/home' : '/welcome',
      routes: {
        '/welcome': (_) => const WelcomePage(),
        '/register': (_) => const RegisterPage(),
        '/login': (_) => const LoginPage(),
        '/home': (_) => const MainShell(),
      },
    );
  }
}
