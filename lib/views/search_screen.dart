import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../view_models/map_view_model.dart';
import '../models/map_state.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final Function(String) onSearch;

  const SearchScreen({super.key, required this.onSearch});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submitSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      // Trigger search but don't close screen yet
      widget.onSearch(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch the map state to get search results and loading status
    final mapState = ref.watch(mapViewModelProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey),
          onPressed: () {
            // Clear results when closing
            ref.read(mapViewModelProvider.notifier).clearSearchResults();
            Navigator.pop(context);
          },
        ),
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: "Search location...",
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
          style: const TextStyle(fontSize: 18, color: Colors.black87),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _submitSearch(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.grey),
            onPressed: () {
              _searchController.clear();
              ref.read(mapViewModelProvider.notifier).clearSearchResults();
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: Colors.grey[200],
            height: 1.0,
          ),
        ),
      ),
      body: mapState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(context, mapState),
    );
  }

  Widget _buildBody(BuildContext context, MapState mapState) {
    // Check if we have results
    if (mapState.searchResults.isNotEmpty) {
      return ListView.builder(
        itemCount: mapState.searchResults.length,
        itemBuilder: (context, index) {
          final result = mapState.searchResults[index];
          return ListTile(
            leading: const Icon(Icons.location_on, color: Colors.red),
            title: Text(
              result.locationName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              result.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () {
              // Select location and close search
              ref
                  .read(mapViewModelProvider.notifier)
                  .selectLocation(result.position, zoomLevel: 17.0);
              Navigator.pop(context);
            },
          );
        },
      );
    }

    // Default view (Recent searches & Current location)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Current Location Option
        ListTile(
          leading: const CircleAvatar(
            backgroundColor: Colors.red,
            child: Icon(Icons.my_location, color: Colors.white, size: 20),
          ),
          title: const Text(
            "Your Current Location",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: const Text("Use GPS to find where you are"),
          onTap: () {
            ref.read(mapViewModelProvider.notifier).useCurrentLocation();
            Navigator.pop(context);
          },
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            "Recent Searches",
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: mapState.recentSearches.isEmpty
              ? Center(
                  child: Text(
                    "No recent searches",
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: mapState.recentSearches.length,
                  itemBuilder: (context, index) {
                    final item = mapState.recentSearches[index];
                    return _buildRecentSearchItem(
                        item.locationName, item.address, () {
                      ref
                          .read(mapViewModelProvider.notifier)
                          .selectLocation(item.position, zoomLevel: 17.0);
                      Navigator.pop(context);
                    });
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildRecentSearchItem(
      String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: const Icon(Icons.history, color: Colors.grey),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
    );
  }
}
