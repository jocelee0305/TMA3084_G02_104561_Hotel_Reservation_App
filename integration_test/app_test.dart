// COMMAND (PowerShell, project root):
// flutter test integration_test/app_test.dart -d emulator-5554 `
//   --dart-define-from-file=env.json `
//   --dart-define-from-file=e2e.env.json
// env.json supplies MAPTILER_KEY; e2e.env.json supplies E2E_EMAIL and E2E_PASSWORD.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/core/firebase/firebase_options.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const _testEmail = String.fromEnvironment('E2E_EMAIL');
const _testPassword = String.fromEnvironment('E2E_PASSWORD');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAppCheck.instance.activate(
      providerAndroid: AndroidDebugProvider(),
    );
  });

  // Always exercise the same fresh, signed-out journey.
  setUp(() async {
    await FirebaseAuth.instance.signOut();
  });

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(const HotelApp());
    // Fixed wait instead of pumpAndSettle, because the welcome page
    // has animations that may never fully settle.
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets(
    'welcome -> validation -> login -> hotel -> room -> booking confirmation',
    (tester) async {
      expect(_testEmail, isNotEmpty, reason: 'E2E_EMAIL was not provided.');
      expect(
        _testPassword,
        isNotEmpty,
        reason: 'E2E_PASSWORD was not provided.',
      );

      final guestName = 'E2E test ${DateTime.now().millisecondsSinceEpoch}';

      await start(tester);
      expect(find.text('VERDA'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);

      await tapText(tester, 'Login');
      expect(find.text('Welcome Back'), findsOneWidget);

      // Check validation, then continue the same app session with valid details.
      await tapText(tester, 'Login');
      expect(find.text('Please enter your email'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), _testEmail);
      await tester.enterText(fields.at(1), _testPassword);
      await tester.tap(find.text('Login'));
      await tester.pump();

      await tester.runAsync(() async {
        await FirebaseAuth.instance
            .authStateChanges()
            .firstWhere((user) => user != null)
            .timeout(const Duration(seconds: 30));
      });
      await tester.pumpAndSettle();

      // Wait for the live hotel query before choosing the first listed hotel.
      final hotelTile = find.byType(ListTile).first;
      await _waitFor(tester, hotelTile);
      await tester.tap(hotelTile);
      await tester.pumpAndSettle();
      await _waitFor(tester, find.text('Choose a room'));
      await tester.tap(find.text('Choose a room'));
      await tester.pumpAndSettle();

      // Open the first room's panel, then continue to its booking form.
      final roomTiles = find.byType(ListTile);
      await _waitFor(tester, roomTiles);
      final firstRoomHeader = roomTiles.first;
      final roomNameFinder = find
          .descendant(of: firstRoomHeader, matching: find.byType(Text))
          .first;
      await tester.ensureVisible(roomNameFinder);
      await tester.tap(roomNameFinder);
      await tester.pumpAndSettle();
      final chooseFirstRoom = find
          .widgetWithText(FilledButton, 'Choose this room')
          .first;
      await tester.ensureVisible(chooseFirstRoom);
      await tester.tap(chooseFirstRoom);
      await tester.pumpAndSettle();
      await _waitFor(tester, find.text('Guest name'));

      final bookingFields = find.byType(TextFormField);
      await tester.enterText(bookingFields.at(0), guestName);
      await tester.enterText(bookingFields.at(1), '0123456789');

      // The picker opens with its valid initial date selected. Accept that date
      // for check-in, then the following day for check-out.
      await tester.ensureVisible(find.text('Choose check-in date'));
      await tester.tap(find.text('Choose check-in date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Choose check-out date'));
      await tester.tap(find.text('Choose check-out date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.tap(find.byType(CheckboxListTile));
      await tester.ensureVisible(find.text('Reserve'));
      await tester.tap(find.text('Reserve'));

      await _waitFor(tester, find.text('Your reservation is confirmed'));
      expect(find.text('Booking Confirmed'), findsOneWidget);

      // The test uses the live Firestore project. Mark its uniquely named
      // reservation cancelled so it cannot be mistaken for a guest booking.
      final user = FirebaseAuth.instance.currentUser!;
      final testReservations = await tester.runAsync(
        () => FirebaseFirestore.instance
            .collection('reservations')
            .where('userId', isEqualTo: user.uid)
            .where('guest', isEqualTo: guestName)
            .get(),
      );
      expect(testReservations!.docs, hasLength(1));
      await tester.runAsync(
        () => testReservations.docs.single.reference.update({
          'status': 'Cancelled',
        }),
      );
    },
  );
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 120; attempt++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump();
  }
  final visibleText = tester
      .widgetList<Text>(find.byType(Text))
      .map((widget) => widget.data ?? widget.textSpan?.toPlainText() ?? '')
      .where((text) => text.isNotEmpty)
      .join(' | ');
  throw TestFailure(
    'Timed out waiting for $finder. Visible text: $visibleText',
  );
}
