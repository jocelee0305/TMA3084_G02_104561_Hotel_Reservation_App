import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'booking_form_page.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    final snap = await FirebaseFirestore.instance
        .collection('test')
        .limit(1)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 10));
    debugPrint('>>> Firestore 连接成功，test 集合有 ${snap.docs.length} 个文档');
  } catch (e) {
    debugPrint('>>> Firestore 连接失败: $e');
  }

  runApp(const HotelApp());
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF00897B),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F8F7),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const BookingFormPage(),
    );
  }
}
