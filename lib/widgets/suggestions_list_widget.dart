import 'package:flutter/material.dart';
import 'package:maps_flutter/services/search_service.dart';

class SuggestionsListWidget extends StatelessWidget {
  final List<PlaceSuggestion> suggestions;
  final Function(PlaceSuggestion)
      onSuggestionSelected;

  const SuggestionsListWidget({
    super.key,
    required this.suggestions,
    required this.onSuggestionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints:
          const BoxConstraints(
        maxHeight: 250,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
                12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount:
            suggestions.length,
        separatorBuilder:
            (_, __) =>
                const Divider(
                  height: 1,
                ),
        itemBuilder:
            (context, index) {
          final suggestion =
              suggestions[index];

          return ListTile(
            leading:
                const Icon(
              Icons
                  .location_on_outlined,
              color: Colors.red,
            ),
            title: Text(
              suggestion.name,
            ),
            subtitle: Text(
              suggestion.fullAddress,
              maxLines: 1,
              overflow:
                  TextOverflow
                      .ellipsis,
            ),
            onTap: () {
              onSuggestionSelected(
                  suggestion);
            },
          );
        },
      ),
    );
  }
}