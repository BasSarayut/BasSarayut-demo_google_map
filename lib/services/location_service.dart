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

  Future<List<Location>> searchLocation(String query) async {
    try {
      await setLocaleIdentifier('th_TH');
      // Append Thailand to context to help with local results
      final String searchQuery = "$query Thailand";
      List<Location> locations = await locationFromAddress(searchQuery);
      return locations;
    } catch (e) {
      debugPrint("Search error: $e");
    }
    return [];
  }

  String formatAddress(Placemark placemark) {
    final components = <String>[];

    if (placemark.street != null && placemark.street!.isNotEmpty) {
      components.add(placemark.street!);
    }
    if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) {
      components.add(placemark.subLocality!); // Tambon
    }
    if (placemark.locality != null && placemark.locality!.isNotEmpty) {
      components.add(placemark.locality!); // Amphoe
    }
    if (placemark.subAdministrativeArea != null &&
        placemark.subAdministrativeArea!.isNotEmpty) {
      // Avoid duplication if subAdministrativeArea is same as locality or province
      if (!components.contains(placemark.subAdministrativeArea)) {
        components.add(placemark.subAdministrativeArea!);
      }
    }
    if (placemark.administrativeArea != null &&
        placemark.administrativeArea!.isNotEmpty) {
      components.add(placemark.administrativeArea!); // Province
    }
    if (placemark.postalCode != null && placemark.postalCode!.isNotEmpty) {
      components.add(placemark.postalCode!); // Postal Code
    }
    if (placemark.country != null && placemark.country!.isNotEmpty) {
      components.add(placemark.country!);
    }

    return components.join(', ');
  }
}
