import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/album.dart';
import '../providers/collection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/album_artwork.dart';
import '../widgets/notes_dialog.dart';
import '../widgets/rating_stars.dart';
import '../widgets/track_list.dart';

class AlbumDetailScreen extends StatelessWidget {
  final String albumId;

  final Album? preview;
  const AlbumDetailScreen({super.key, required this.albumId, this.preview});

  Future<void> save(BuildContext context, Future<void> change) async {
    try {
      await change;
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Zmenu sa nepodarilo uložiť.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    //read the latest saved album when the collection changes
    final collection = context.watch<CollectionProvider>();
    final album = collection.findById(albumId) ?? preview;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Späť',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail albumu'),
        actions: [
          if (album != null && album.status == AlbumStatus.owned)
            IconButton(
              tooltip: album.isFavourite
                  ? 'Odobrať z obľúbených'
                  : 'Pridať medzi obľúbené',
              icon: Icon(
                album.isFavourite ? Icons.favorite : Icons.favorite_border,
              ),
              onPressed: () =>
                  save(context, collection.toggleFavourite(albumId)),
            ),
        ],
      ),
      body: SafeArea(
        child: album == null
            ? const Center(child: Text('Album sa nenašiel.'))
            : SingleChildScrollView(
                padding: pagePadding,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: Hero(
                            tag: album.id,
                            child: AlbumArtwork(
                              title: album.title,
                              url: album.artworkUrl,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          album.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          [
                            album.artist,
                            if (album.releaseYear != null) album.releaseYear,
                            if (album.vinylCount != null)
                              '${album.vinylCount} LP',
                          ].join(' · '),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        if (album.genre != null)
                          Text(
                            album.genre!,
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        if (album.status == AlbumStatus.owned)
                          RatingStars(
                            rating: album.rating,
                            onChanged: (value) => save(
                              context,
                              collection.setRating(albumId, value),
                            ),
                          ),
                        const SizedBox(height: 8),
                        if (album.status == null)
                          FilledButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Pridať do zbierky'),
                            onPressed: () => save(
                              context,
                              collection.add(album, AlbumStatus.owned),
                            ),
                          )
                        else
                          ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tileColor: theme.colorScheme.surface,
                            title: const Text('Poznámky'),
                            subtitle: album.notes.isEmpty
                                ? null
                                : Text(album.notes),
                            trailing: Icon(
                              Icons.edit_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            onTap: () => showDialog<void>(
                              context: context,
                              builder: (_) => NotesDialog(
                                notes: album.notes,
                                onSave: (value) =>
                                    collection.setNotes(albumId, value),
                              ),
                            ),
                          ),
                        const SizedBox(height: 28),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Skladby',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TrackList(tracks: album.tracks),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
