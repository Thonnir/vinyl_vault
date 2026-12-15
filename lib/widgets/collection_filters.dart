import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../models/album.dart';
import '../models/collection_view.dart';
import '../theme/app_theme.dart';

Map<AlbumSort, String> sortLabels(BuildContext context) => {
  AlbumSort.artist: context.l10n.artist,
  AlbumSort.title: context.l10n.title,
  AlbumSort.year: context.l10n.year,
  AlbumSort.added: context.l10n.added,
  AlbumSort.rating: context.l10n.rating,
};

class CollectionFilters extends StatefulWidget {
  final CollectionView current;
  final List<Album> albums;

  const CollectionFilters({
    super.key,
    required this.current,
    required this.albums,
  });

  @override
  State<CollectionFilters> createState() => _CollectionFiltersState();
}

class _CollectionFiltersState extends State<CollectionFilters> {
  //keep changes here until the user taps apply
  late final draft = CollectionView(
    sort: widget.current.sort,
    artist: widget.current.artist,
    genre: widget.current.genre,
    favouritesOnly: widget.current.favouritesOnly,
  );

  Widget dropdown(
    String label,
    String all,
    Iterable<String?> values,
    String? selected,
    ValueChanged<String?> onChanged,
  ) {
    final options = <String, String>{};
    for (final value in [...values, selected]) {
      final text = value?.trim() ?? '';
      if (text.isNotEmpty) options[text.toLowerCase()] = text;
    }
    final keys = options.keys.toList()..sort();
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      hint: Text(all),
      items: [
        DropdownMenuItem(value: '', child: Text(all)),
        for (final key in keys)
          DropdownMenuItem(
            value: options[key],
            child: Text(options[key]!, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (value) => onChanged(value == '' ? null : value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: pagePadding.copyWith(top: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.sortBy,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final item in sortLabels(context).entries)
                  ChoiceChip(
                    label: Text(item.value),
                    selected: item.key == draft.sort,
                    showCheckmark: false,
                    selectedColor: Theme.of(context).colorScheme.primary,
                    labelStyle: TextStyle(
                      color: item.key == draft.sort
                          ? Theme.of(context).colorScheme.onPrimary
                          : null,
                    ),
                    onSelected: (_) => setState(() => draft.sort = item.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.filters,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.onlyFavourites),
              value: draft.favouritesOnly,
              onChanged: (value) =>
                  setState(() => draft.favouritesOnly = value),
            ),
            dropdown(
              context.l10n.artist,
              context.l10n.allArtists,
              widget.albums.map((a) => a.artist),
              draft.artist,
              (v) => draft.artist = v,
            ),
            const SizedBox(height: 12),
            dropdown(
              context.l10n.genre,
              context.l10n.allGenres,
              widget.albums.map((a) => a.genre),
              draft.genre,
              (v) => draft.genre = v,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(context, draft),
              child: Text(context.l10n.apply),
            ),
          ],
        ),
      ),
    );
  }
}
