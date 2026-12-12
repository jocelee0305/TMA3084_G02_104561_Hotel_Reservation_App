import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:free_map/free_map.dart';

import 'package:hotel_reservation_app/features/hotels/map_page.dart';

import 'package:hotel_reservation_app/features/hotels/room_list_page.dart';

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
          const SizedBox(height: 8),
          Builder(
            builder: (_) {
              final lat = hotel['latitude'];
              final lng = hotel['longitude'];
              if (lat is! num || lng is! num) {
                return const Text('Location not available');
              }
              final point = LatLng(lat.toDouble(), lng.toDouble());
              return SizedBox(
                height: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: point,
                      initialZoom: 15,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                            '?key=$mapTilerKey',
                        userAgentPackageName:
                            'com.example.hotel_reservation_app',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: point,
                            width: 40,
                            height: 40,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.map_outlined),
            label: const Text('Open full map'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MapPage(firestore: firestore)),
            ),
          ),
        ],
      ),
    );
  }
}
