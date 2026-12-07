import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';

Future<void> pumpRooms(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const MaterialApp(
      home: RoomListPage(
        guests: 4,
        checkIn: '20/11/2026',
      ),
    ),
  );
}

void main() {
  testWidgets('shows the booking details and Firestore fallback', (tester) async {
    await pumpRooms(tester);

    expect(find.text('Check-in 20/11/2026\n4 guests'), findsOneWidget);
    expect(find.text('Room data is unavailable'), findsOneWidget);
  });
}
