import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:maps_flutter/providers/map_provider.dart';
import 'package:maps_flutter/widgets/search_bar_widget.dart';
import 'package:maps_flutter/widgets/suggestions_list_widget.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapState = ref.watch(mapProvider);
    final mapNotifier = ref.read(mapProvider.notifier);

    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          MapWidget(
            key: const ValueKey('mapWidget'),
            styleUri: mapState.currentStyle,
            cameraOptions: CameraOptions(
              center: Point(coordinates: Position(-122.4194, 37.7749)),
              zoom: 10,
            ),
            onMapCreated: mapNotifier.onMapCreated,
          ),

          Positioned(
            top: statusBarHeight + 16,
            left: 20,
            right: 20,
            child: SearchBarWidget(
              textValue: mapState.selectedPlaceName,
              onChanged: mapNotifier.onSearchChanged,
              onClear: () {
                mapNotifier.hideSuggestions();
                mapNotifier.clearRoute();
              },
            ),
          ),
          if (mapState.showSuggestions)
            Positioned(
              top:
                  statusBarHeight + 16 + 56, // Adjust based on SearchBar height
              left: 20,
              right: 20,
              child: SuggestionsListWidget(
                suggestions: mapState.suggestions,
                onSuggestionSelected: mapNotifier.onSuggestionSelected,
              ),
            ),

          Positioned(
            bottom: mapState.currentRoute != null ? 190 : 110,
            right: 16,
            child: FloatingActionButton(
              elevation: 3,
              heroTag: 'location',
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue,
              onPressed: () => mapNotifier.recenterLocation(),
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }
}
