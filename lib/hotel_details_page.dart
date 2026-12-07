import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'room_list_page.dart';

class HotelDetailsPage extends StatelessWidget {
  const HotelDetailsPage({
    super.key,
    required this.firestore,
    required this.hotelId,
    required this.hotel,
  });

  final FirebaseFirestore firestore;
  final String hotelId;
  final Map<String, dynamic> hotel;

  @override
  Widget build(BuildContext context) {
    final name = hotel['name'] ?? 'Hotel';
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 4),
              Text(hotel['city'] ?? '-'),
            ],
          ),
          const SizedBox(height: 12),
          Text(hotel['description'] ?? ''),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RoomListPage(
                  firestore: firestore,
                  hotelId: hotelId,
                  hotelName: name,
                ),
              ),
            ),
            icon: const Icon(Icons.bed),
            label: const Text('Choose a room'),
          ),
          const SizedBox(height: 24),
          Text('Location', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('${hotel['latitude'] ?? '-'}, ${hotel['longitude'] ?? '-'}'),
          const Text('(Map will be added in Lab 08)'),
        ],
      ),
    );
  }
}
