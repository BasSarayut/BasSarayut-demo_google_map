import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:location/location.dart' as loc;

class LocationException implements Exception {
  final String message;
  LocationException(this.message);

  @override
  String toString() => message;
}

class LocationService {
  final loc.Location _location = loc.Location();

  Future<void> checkPermission() async {
    bool serviceEnabled;
    loc.PermissionStatus permissionGranted;

    serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        throw LocationException('Location services are disabled.');
      }
    }

    permissionGranted = await _location.hasPermission();
    if (permissionGranted == loc.PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != loc.PermissionStatus.granted) {
        throw LocationException('Location permission denied.');
      }
    }
  }

  Future<loc.LocationData> getCurrentLocation() async {
    await checkPermission();
    return await _location.getLocation();
  }

  Future<Placemark?> getPlaceMark(double latitude, double longitude) async {
    try {
      await setLocaleIdentifier('th_TH');
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        return placemarks.first;
      }
    } catch (e) {
      // Handle geocoding errors or return null
      debugPrint("Geocoding error: $e");
    }
    return null;
  }

  Future<Location?> searchLocation(String query) async {
    try {
      await setLocaleIdentifier('th_TH');
      List<Location> locations = await locationFromAddress(query);
      if (locations.isNotEmpty) {
        return locations.first;
      }
    } catch (e) {
      debugPrint("Search error: $e");
    }
    return null;
  }
}
