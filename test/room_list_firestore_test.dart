import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/hotels/room_list_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows a message when Firestore is not available', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RoomListPage()));
    expect(find.text('Room data is unavailable'), findsOneWidget);
  });

  testWidgets('shows a message when the hotel has no rooms', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RoomListPage(
          firestore: FakeFirebaseFirestore(),
          hotelId: 'h1',
          hotelName: 'My Inn',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No rooms available'), findsOneWidget);
  });

  testWidgets('lists rooms, expands one and opens the booking form', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = FakeFirebaseFirestore();
    await db.collection('hotels').doc('h1').collection('rooms').doc('r1').set({
      'type': 'Family Room',
      'pricePerNight': 180,
      'capacity': 4,
      'description': '2 queen beds',
    });

    await tester.pumpWidget(
      MaterialApp(
        home: RoomListPage(
          firestore: db,
          hotelId: 'h1',
          hotelName: 'My Inn',
          guests: 2,
          checkIn: '20/12/2026',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Inn'), findsOneWidget);
    expect(find.text('Family Room'), findsOneWidget);
    expect(find.text('RM 180 / night'), findsOneWidget);

    await tester.tap(find.text('Family Room'));
    await tester.pumpAndSettle();
    expect(find.text('Up to 4 guests'), findsOneWidget);

    await tester.tap(find.text('Choose this room'));
    await tester.pumpAndSettle();
    expect(find.text('Reserve'), findsOneWidget);
  });
}
