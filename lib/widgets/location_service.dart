import 'package:geolocator/geolocator.dart';

class LocationService {
  static Future<Position?> getCurrentLocation() async {
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  static Future<String?> getAddressFromCoordinates(
    double lat,
    double lng,
  ) async {
    return "Address not implemented";
  }

  static Future<Position?> getCoordinatesFromAddress(String address) async {
    return null;
  }

  static String formatDistance(double distance) {
    return "${distance.toStringAsFixed(1)} km";
  }
}
