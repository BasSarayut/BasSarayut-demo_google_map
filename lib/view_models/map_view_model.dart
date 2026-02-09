import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:location/location.dart' as loc;
import '../services/location_service.dart';
import '../models/map_state.dart';

import '../services/local_storage_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final mapViewModelProvider =
    StateNotifierProvider<MapViewModel, MapState>((ref) {
  final locationService = ref.watch(locationServiceProvider);
  final localStorageService = ref.watch(localStorageServiceProvider);
  return MapViewModel(locationService, localStorageService);
});

class MapViewModel extends StateNotifier<MapState> {
  final LocationService _locationService;
  final LocalStorageService _localStorageService; // Add this
  GoogleMapController? _mapController;
  Timer? _debounceTimer;

  MapViewModel(this._locationService, this._localStorageService)
      : super(MapState()) {
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final recent = await _localStorageService.loadRecentSearches();
    state = state.copyWith(recentSearches: recent);
  }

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
          currentZoom: 15.0, // Default initial zoom
        );

        // Setup initial view
        _animateCamera(newLocation, zoom: 15.0);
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

  void onCameraMove(CameraPosition position) {
    state = state.copyWith(currentZoom: position.zoom);
  }

  Future<void> selectLocation(LatLng position, {double? zoomLevel}) async {
    _updateSelectedLocation(position);

    // Smart Zoom: Use provided zoom, or keep current zoom
    final double targetZoom = zoomLevel ?? state.currentZoom;
    _animateCamera(position, zoom: targetZoom);

    // Debounce address fetching
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () async {
      await _fetchAddress(position);
      // Save to history after address is fetched
      if (state.selectedAddress != null) {
        _addToHistory(MapSearchResult(
          locationName: state.selectedPlaceName ?? "Selected Location",
          address: state.selectedAddress!,
          position: position,
        ));
      }
    });
  }

  Future<void> _addToHistory(MapSearchResult item) async {
    final List<MapSearchResult> updatedList = List.from(state.recentSearches);

    // Remove duplicates based on position (simple check)
    updatedList.removeWhere((element) =>
        element.position.latitude == item.position.latitude &&
        element.position.longitude == item.position.longitude);

    // Add to top
    updatedList.insert(0, item);

    // Limit to 10
    if (updatedList.length > 10) {
      updatedList.removeLast();
    }

    state = state.copyWith(recentSearches: updatedList);
    await _localStorageService.saveRecentSearches(updatedList);
  }

  Future<void> useCurrentLocation() async {
    if (state.currentLocation != null) {
      _updateSelectedLocation(state.currentLocation!);
      _animateCamera(state.currentLocation!, zoom: 15.0);
      await _fetchAddress(state.currentLocation!);
    } else {
      state = state.copyWith(errorMessage: "Current location not found");
    }
  }

  void _updateSelectedLocation(LatLng position) {
    final Marker newMarker = Marker(
      markerId: const MarkerId('selected_location'),
      position: position,
    );

    state = state.copyWith(
      selectedLocation: position,
      selectedAddress: null, // Reset address while fetching
      selectedPlaceName: null, // Reset place name
      markers: {newMarker},
    );

    _addToLog("Selected Location: ${position.latitude}, ${position.longitude}");
  }

  Future<void> _fetchAddress(LatLng position) async {
    try {
      final geo.Placemark? placemark = await _locationService.getPlaceMark(
          position.latitude, position.longitude);

      if (placemark != null) {
        final address = _locationService.formatAddress(placemark);

        // Extract place name
        String? placeName;
        if (placemark.name != null &&
            placemark.name!.isNotEmpty &&
            placemark.name != placemark.street) {
          placeName = placemark.name;
        } else if (placemark.street != null && placemark.street!.isNotEmpty) {
          placeName = placemark.street;
        } else {
          placeName = "Selected Location";
        }

        state = state.copyWith(
            selectedAddress: address, selectedPlaceName: placeName);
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
    state = state.copyWith(isLoading: true, searchResults: []);

    try {
      final List<geo.Location> locations =
          await _locationService.searchLocation(query);

      if (locations.isNotEmpty) {
        final List<MapSearchResult> results = [];

        for (final location in locations) {
          try {
            final geo.Placemark? placemark = await _locationService
                .getPlaceMark(location.latitude, location.longitude);

            String name = query; // Default to query if no specific name found
            String address = "";

            if (placemark != null) {
              address = _locationService.formatAddress(placemark);
              // Try to find a better name from placemark
              if (placemark.name != null && placemark.name!.isNotEmpty) {
                name = placemark.name!;
              } else if (placemark.street != null &&
                  placemark.street!.isNotEmpty) {
                name = placemark.street!;
              }
            }

            results.add(MapSearchResult(
              locationName: name,
              address: address,
              position: LatLng(location.latitude, location.longitude),
            ));
          } catch (e) {
            debugPrint("Error processing location result: $e");
          }
        }

        state = state.copyWith(searchResults: results);
      } else {
        state = state.copyWith(errorMessage: "Location not found");
      }
    } catch (e) {
      state = state.copyWith(errorMessage: "Search failed: $e");
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void _animateCamera(LatLng target, {double zoom = 15.0}) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: zoom,
        ),
      ),
    );
  }

  void clearSearchResults() {
    state = state.copyWith(searchResults: []);
  }

  void _addToLog(String log) {
    debugPrint(log);
  }
}
