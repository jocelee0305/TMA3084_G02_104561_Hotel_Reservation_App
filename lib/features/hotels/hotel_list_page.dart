import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/features/hotels/hotel_details_page.dart';

class HotelListPage extends StatelessWidget {
  const HotelListPage({super.key, this.firestore, this.onLogout});

  final FirebaseFirestore? firestore;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final db = firestore ?? FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel'),
        actions: [
          if (onLogout != null)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Log out',
              onPressed: onLogout,
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final aPrice = a.data()['price'];
              final bPrice = b.data()['price'];
              final aValid = aPrice is num;
              final bValid = bPrice is num;

              if (aValid && bValid) {
                return aPrice.compareTo(bPrice);
              }
              if (aValid) return -1;
              if (bValid) return 1;
              return 0;
            });
          if (docs.isEmpty) {
            return const Center(child: Text('No hotels yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final name = (data['name'] ?? '-') as String;
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.hotel)),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${data['city'] ?? '-'}  |  RM ${data['price'] ?? '-'} per night',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HotelDetailsPage(
                        firestore: db,
                        hotelId: docs[index].id,
                        hotel: docs[index].data(),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
