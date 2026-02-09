import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/map_state.dart';

class LocalStorageService {
  static const String _recentSearchesKey = 'recent_searches';

  Future<void> saveRecentSearches(List<MapSearchResult> items) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      items.map((item) => item.toJson()).toList(),
    );
    await prefs.setString(_recentSearchesKey, encodedData);
  }

  Future<List<MapSearchResult>> loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_recentSearchesKey);

    if (encodedData == null) {
      return [];
    }

    try {
      final List<dynamic> decodedData = jsonDecode(encodedData);
      return decodedData.map((item) => MapSearchResult.fromJson(item)).toList();
    } catch (e) {
      // In case of data corruption
      return [];
    }
  }
}
