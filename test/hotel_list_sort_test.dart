import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/hotels/hotel_list_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('sorts hotels by numeric price ascending', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final db = FakeFirebaseFirestore();
    await db.collection('hotels').doc('hotel_a').set({
      'name': 'Hotel A',
      'city': 'A',
      'price': 300,
    });
    await db.collection('hotels').doc('hotel_b').set({
      'name': 'Hotel B',
      'city': 'B',
      'price': 100,
    });
    await db.collection('hotels').doc('hotel_c').set({
      'name': 'Hotel C',
      'city': 'C',
      'price': 200,
    });

    await tester.pumpWidget(
      MaterialApp(home: HotelListPage(firestore: db)),
    );
    await tester.pumpAndSettle();

    final bTop = tester.getTopLeft(find.text('Hotel B')).dy;
    final cTop = tester.getTopLeft(find.text('Hotel C')).dy;
    final aTop = tester.getTopLeft(find.text('Hotel A')).dy;

    expect(bTop, lessThan(cTop));
    expect(cTop, lessThan(aTop));
  });
}
