import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/booking/booking_form_page.dart';
import 'package:hotel_reservation_app/features/hotels/hotel_list_page.dart';
import 'package:hotel_reservation_app/features/hotels/map_page.dart';
import 'package:material_ui/material_ui.dart';

void setLandscapeSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 360);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('hotel list lays out in landscape', (tester) async {
    setLandscapeSize(tester);
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('hotels').doc('hotel_a').set({
      'name': 'Hotel A',
      'city': 'Kota Samarahan',
      'price': 120,
    });

    await tester.pumpWidget(
      MaterialApp(home: HotelListPage(firestore: firestore)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hotel A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('booking form lays out in landscape', (tester) async {
    setLandscapeSize(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: BookingFormPage(
          firestore: FakeFirebaseFirestore(),
          auth: MockFirebaseAuth(signedIn: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reserve'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hotel map lays out in landscape', (tester) async {
    setLandscapeSize(tester);

    await tester.pumpWidget(
      MaterialApp(home: MapPage(firestore: FakeFirebaseFirestore())),
    );
    await tester.pump();

    expect(find.byTooltip('Locate me'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
