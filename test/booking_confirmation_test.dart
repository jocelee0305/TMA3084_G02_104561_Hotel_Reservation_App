import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/booking/booking_confirmation_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the booking details and returns with Done', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BookingConfirmationPage(
                    hotelName: 'My Inn',
                    roomType: 'Family Room',
                    guest: 'Ali Hassan',
                    checkIn: '20/12/2026',
                    checkOut: '22/12/2026',
                    nights: 2,
                    total: 360,
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.text('My Inn'), findsOneWidget);
    expect(find.text('Room: Family Room'), findsOneWidget);
    expect(find.text('Guest: Ali Hassan'), findsOneWidget);
    expect(find.text('2 night(s)'), findsOneWidget);
    expect(find.text('Total: RM 360.00'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Open'), findsOneWidget);
  });
}
