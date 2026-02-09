import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:location/location.dart' as loc;
import '../services/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final mapViewModelProvider =
    StateNotifierProvider<MapViewModel, MapState>((ref) {
  final locationService = ref.watch(locationServiceProvider);
  return MapViewModel(locationService);
});

class MapState {
  final LatLng? currentLocation;
  final LatLng? selectedLocation;
  final String? selectedAddress;
  final Set<Marker> markers;
  final bool isLoading;
  final String? errorMessage;
  final MapType mapType;

  MapState({
    this.currentLocation,
    this.selectedLocation,
    this.selectedAddress,
    this.markers = const {},
    this.isLoading = false,
    this.errorMessage,
    this.mapType = MapType.normal,
  });

  MapState copyWith({
    LatLng? currentLocation,
    LatLng? selectedLocation,
    String? selectedAddress,
    Set<Marker>? markers,
    bool? isLoading,
    String? errorMessage,
    MapType? mapType,
  }) {
    return MapState(
      currentLocation: currentLocation ?? this.currentLocation,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      markers: markers ?? this.markers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      mapType: mapType ?? this.mapType,
    );
  }
}

class MapViewModel extends StateNotifier<MapState> {
  final LocationService _locationService;
  GoogleMapController? _mapController;
  Timer? _debounceTimer;

  MapViewModel(this._locationService) : super(MapState());

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  void setMapType(MapType type) {
    state = state.copyWith(mapType: type);
  }

  Future<void> getCurrentLocation() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final loc.LocationData locationData =
          await _locationService.getCurrentLocation();

      if (locationData.latitude != null && locationData.longitude != null) {
        final LatLng newLocation =
            LatLng(locationData.latitude!, locationData.longitude!);

        state = state.copyWith(
          currentLocation: newLocation,
          isLoading: false,
        );

        // Setup initial view
        _animateCamera(newLocation);
      } else {
        state = state.copyWith(
            isLoading: false, errorMessage: "Location unavailable");
        _addToLog("Location unavailable");
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      _addToLog("Error getting location: $e");
    }
  }

  Future<void> selectLocation(LatLng position) async {
    _updateSelectedLocation(position);

    // Debounce address fetching
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () async {
      await _fetchAddress(position);
    });
  }

  Future<void> useCurrentLocation() async {
    if (state.currentLocation != null) {
      _updateSelectedLocation(state.currentLocation!);
      _animateCamera(state.currentLocation!);
      await _fetchAddress(state.currentLocation!);
    } else {
      state = state.copyWith(errorMessage: "Current location not found");
    }
  }

  void _updateSelectedLocation(LatLng position) {
    final Marker newMarker = Marker(
      markerId: const MarkerId('selected_location'),
      position: position,
      // infoWindow: InfoWindow(
      //   title: 'Selected Location',
      //   snippet: '${position.latitude}, ${position.longitude}',
      //   onTap: () {
      //     _addToLog(
      //         "Selected Location: ${position.latitude}, ${position.longitude}");
      //   },
      // ),
    );

    state = state.copyWith(
      selectedLocation: position,
      selectedAddress: null, // Reset address while fetching
      markers: {newMarker},
    );

    _addToLog("Selected Location: ${position.latitude}, ${position.longitude}");
  }

  Future<void> _fetchAddress(LatLng position) async {
    try {
      final geo.Placemark? placemark = await _locationService.getPlaceMark(
          position.latitude, position.longitude);

      if (placemark != null) {
        // Construct address with Thai format in mind (Sub-district, District, Province, Zip)
        final components = <String>[];

        if (placemark.street != null && placemark.street!.isNotEmpty) {
          components.add(placemark.street!);
        }
        if (placemark.subLocality != null &&
            placemark.subLocality!.isNotEmpty) {
          components.add(placemark.subLocality!); // Tambon
        }
        if (placemark.locality != null && placemark.locality!.isNotEmpty) {
          components.add(placemark.locality!); // Amphoe
        }
        if (placemark.subAdministrativeArea != null &&
            placemark.subAdministrativeArea!.isNotEmpty) {
          // sometimes this contains additional district info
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

        final address = components.join(', ');

        state = state.copyWith(selectedAddress: address);
        _addToLog("Address found: $address");
      } else {
        state = state.copyWith(selectedAddress: "Address not found");
      }
    } catch (e) {
      state = state.copyWith(selectedAddress: "Error fetching address");
      _addToLog("Error fetching address: $e");
    }
  }

  Future<void> searchLocation(String query) async {
    _addToLog("Searching for: $query");
    state = state.copyWith(isLoading: true);

    try {
      final geo.Location? location =
          await _locationService.searchLocation(query);
      if (location != null) {
        final LatLng position = LatLng(location.latitude, location.longitude);
        await selectLocation(position);
        _animateCamera(position);
      } else {
        state = state.copyWith(errorMessage: "Location not found");
      }
    } catch (e) {
      state = state.copyWith(errorMessage: "Search failed: $e");
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void _animateCamera(LatLng target) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: 15,
        ),
      ),
    );
  }

  void _addToLog(String log) {
    debugPrint(log);
  }
}
