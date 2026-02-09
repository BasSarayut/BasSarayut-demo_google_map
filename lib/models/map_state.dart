import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapSearchResult {
  final String locationName;
  final String address;
  final LatLng position;

  MapSearchResult({
    required this.locationName,
    required this.address,
    required this.position,
  });

  Map<String, dynamic> toJson() {
    return {
      'locationName': locationName,
      'address': address,
      'latitude': position.latitude,
      'longitude': position.longitude,
    };
  }

  factory MapSearchResult.fromJson(Map<String, dynamic> json) {
    return MapSearchResult(
      locationName: json['locationName'],
      address: json['address'],
      position: LatLng(json['latitude'], json['longitude']),
    );
  }
}

class MapState {
  final LatLng? currentLocation;
  final LatLng? selectedLocation;
  final String? selectedAddress;
  final String? selectedPlaceName;
  final Set<Marker> markers;
  final bool isLoading;
  final String? errorMessage;
  final MapType mapType;
  final List<MapSearchResult> searchResults;
  final List<MapSearchResult> recentSearches;
  final double currentZoom; // Add this

  MapState({
    this.currentLocation,
    this.selectedLocation,
    this.selectedAddress,
    this.selectedPlaceName,
    this.markers = const {},
    this.isLoading = false,
    this.errorMessage,
    this.mapType = MapType.normal,
    this.searchResults = const [],
    this.recentSearches = const [],
    this.currentZoom = 15.0, // Default zoom
  });

  MapState copyWith({
    LatLng? currentLocation,
    LatLng? selectedLocation,
    String? selectedAddress,
    String? selectedPlaceName,
    Set<Marker>? markers,
    bool? isLoading,
    String? errorMessage,
    MapType? mapType,
    List<MapSearchResult>? searchResults,
    List<MapSearchResult>? recentSearches,
    double? currentZoom,
  }) {
    return MapState(
      currentLocation: currentLocation ?? this.currentLocation,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      selectedPlaceName: selectedPlaceName ?? this.selectedPlaceName,
      markers: markers ?? this.markers,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      mapType: mapType ?? this.mapType,
      searchResults: searchResults ?? this.searchResults,
      recentSearches: recentSearches ?? this.recentSearches,
      currentZoom: currentZoom ?? this.currentZoom,
    );
  }
}
