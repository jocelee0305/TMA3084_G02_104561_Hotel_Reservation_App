import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/features/hotels/location_service.dart';

const mapTilerKey = String.fromEnvironment('MAPTILER_KEY');
const fcsit = LatLng(1.46829, 110.42905); // FCSIT, UNIMAS (slide 41)

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.firestore, this.locate = getCurrentPosition});

  final FirebaseFirestore? firestore;
  final Future<Position> Function() locate;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  late final MapController _map;
  List<HotelPoint> _hotels = [];
  LatLng? _me;
  String? _message;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _map = MapController();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _locateMe() async {
    try {
      final p = await widget.locate();
      if (!mounted) return;
      final nearest = nearestHotel(p.latitude, p.longitude, _hotels);
      setState(() {
        _me = LatLng(p.latitude, p.longitude);
        _isError = false;
        _message = nearest == null
            ? 'No hotels with a location yet.'
            : 'Nearest hotel: ${nearest.hotel.name} '
                  '(${(nearest.meters / 1000).toStringAsFixed(1)} km away)\n'
                  'You: ${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}';
      });
      _map.move(LatLng(p.latitude, p.longitude), 15);
    } on LocationException catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _message = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = widget.firestore ?? FirebaseFirestore.instance;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Map')),
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('hotels').snapshots(),
        builder: (context, snapshot) {
          final hotels = <HotelPoint>[];
          for (final d in snapshot.data?.docs ?? []) {
            final m = d.data() as Map<String, dynamic>;
            final lat = m['latitude'];
            final lng = m['longitude'];
            if (lat is num && lng is num) {
              hotels.add(
                HotelPoint(
                  '${m['name'] ?? 'Hotel'}',
                  lat.toDouble(),
                  lng.toDouble(),
                ),
              );
            }
          }
          _hotels = hotels;

          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: fcsit,
                  initialZoom: 14.0,
                  minZoom: 10.0,
                  maxZoom: 20.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                        '?key=$mapTilerKey',
                    userAgentPackageName: 'com.example.hotel_reservation_app',
                  ),
                  MarkerLayer(
                    rotate: true,
                    markers: [
                      for (final h in hotels)
                        Marker(
                          point: LatLng(h.lat, h.lng),
                          width: 44,
                          height: 44,
                          child: Tooltip(
                            message: h.name,
                            triggerMode: TooltipTriggerMode.tap,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        ),
                      if (_me != null)
                        Marker(
                          point: _me!,
                          width: 44,
                          height: 44,
                          child: const Tooltip(
                            message: 'You are here',
                            triggerMode: TooltipTriggerMode.tap,
                            child: Icon(
                              Icons.my_location,
                              color: Colors.blue,
                              size: 32,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (mapTilerKey.isEmpty)
                const Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'MapTiler key missing. Run with --dart-define-from-file=env.json',
                      ),
                    ),
                  ),
                ),
              if (_message != null)
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  child: Card(
                    color: _isError
                        ? scheme.errorContainer
                        : scheme.primaryContainer,
                    child: ListTile(
                      leading: Icon(
                        _isError ? Icons.location_off : Icons.hotel,
                      ),
                      title: Text(_message!),
                    ),
                  ),
                ),
              Positioned(
                right: 12,
                bottom: 80,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FloatingActionButton.small(
                      heroTag: null,
                      tooltip: 'Go to FCSIT',
                      onPressed: () => _map.move(fcsit, 15),
                      child: const Icon(Icons.school),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: null,
                      tooltip: 'Zoom in',
                      onPressed: () =>
                          _map.move(_map.camera.center, _map.camera.zoom + 1),
                      child: const Icon(Icons.add),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton.small(
                      heroTag: null,
                      tooltip: 'Zoom out',
                      onPressed: () =>
                          _map.move(_map.camera.center, _map.camera.zoom - 1),
                      child: const Icon(Icons.remove),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton(
                      heroTag: null,
                      tooltip: 'Locate me',
                      onPressed: _locateMe,
                      child: const Icon(Icons.my_location),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
