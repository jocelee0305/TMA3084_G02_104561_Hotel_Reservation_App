import 'package:geolocator/geolocator.dart';

class LocationException implements Exception {
  LocationException(this.message);
  final String message;

  @override
  String toString() => message;
}

class HotelPoint {
  const HotelPoint(this.name, this.lat, this.lng);
  final String name;
  final double lat;
  final double lng;
}

///課件 slide 26: check the service, then the permission, then read GPS.
Future<Position> getCurrentPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw LocationException('Location is turned off. Please turn on GPS.');
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied) {
    throw LocationException(
      'Location permission denied. Allow it to find hotels near you.',
    );
  }
  if (permission == LocationPermission.deniedForever) {
    throw LocationException(
      'Location permission is blocked. Enable it in Settings > Apps > Permissions.',
    );
  }
  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );
}

({HotelPoint hotel, double meters})? nearestHotel(
  double lat,
  double lng,
  List<HotelPoint> hotels,
) {
  HotelPoint? best;
  var bestMeters = double.infinity;
  for (final h in hotels) {
    final meters = Geolocator.distanceBetween(lat, lng, h.lat, h.lng);
    if (meters < bestMeters) {
      bestMeters = meters;
      best = h;
    }
  }
  if (best == null) return null;
  return (hotel: best, meters: bestMeters);
}
