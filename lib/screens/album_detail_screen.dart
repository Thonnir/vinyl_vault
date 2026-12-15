import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
import '../models/album.dart';
import '../providers/collection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/album_artwork.dart';
import '../widgets/notes_dialog.dart';
import '../widgets/rating_stars.dart';
import '../widgets/track_list.dart';

import 'album_form_screen.dart';

class AlbumDetailScreen extends StatelessWidget {
  final String albumId;

  final Album? preview;
  const AlbumDetailScreen({super.key, required this.albumId, this.preview});

  Future<void> save(BuildContext context, Future<void> change) async {
    try {
      await change;
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveError)));
    }
  }

  Future<void> confirmRemoval(BuildContext context, Album album) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.removeTitle),
        content: Text(context.l10n.removeQuestion(album.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await save(context, context.read<CollectionProvider>().remove(albumId));
    if (context.mounted &&
        ModalRoute.of(context)?.isCurrent == true &&
        context.read<CollectionProvider>().findById(albumId) == null) {
      Navigator.pop(context);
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
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(context.l10n.details),
        actions: [
          if (album != null && album.status != null)
            IconButton(
              tooltip: context.l10n.editAlbum,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<String>(
                  builder: (_) => AlbumFormScreen(album: album),
                ),
              ),
            ),
          if (album != null && album.status == AlbumStatus.owned)
            IconButton(
              tooltip: album.isFavourite
                  ? context.l10n.unfavourite
                  : context.l10n.favourite,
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
            ? Center(child: Text(context.l10n.missingAlbum))
            : SingleChildScrollView(
                padding: pagePadding,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: _DetailCover(album: album),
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
                        if (album.status == null) ...[
                          FilledButton.icon(
                            icon: const Icon(Icons.add),
                            label: Text(context.l10n.addOwned),
                            onPressed: () => save(
                              context,
                              collection.add(album, AlbumStatus.owned),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.bookmark_add_outlined),
                            label: Text(
                              context.l10n.addWanted,
                              textAlign: TextAlign.center,
                            ),
                            onPressed: () => save(
                              context,
                              collection.add(album, AlbumStatus.wanted),
                            ),
                          ),
                        ] else ...[
                          if (album.status == AlbumStatus.wanted)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FilledButton.icon(
                                icon: const Icon(Icons.album_outlined),
                                label: Text(context.l10n.moveOwned),
                                onPressed: () => save(
                                  context,
                                  collection.moveToCollection(albumId),
                                ),
                              ),
                            ),
                          ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tileColor: theme.colorScheme.surface,
                            title: Text(context.l10n.notes),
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
                        ],
                        const SizedBox(height: 28),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            context.l10n.tracks,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TrackList(
                          tracks: album.tracks,
                          albumArtist: album.artist,
                        ),
                        if (album.status != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: TextButton.icon(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => confirmRemoval(context, album),
                              label: Text(
                                album.status == AlbumStatus.wanted
                                    ? context.l10n.removeWanted
                                    : context.l10n.removeOwned,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _DetailCover extends StatelessWidget {
  final Album album;

  const _DetailCover({required this.album});

  @override
  Widget build(BuildContext context) {
    final scroll = Scrollable.of(context).position;
    return ListenableBuilder(
      listenable: scroll,
      child: Hero(
        tag: album.id,
        child: AlbumArtwork(
          albumId: album.id,
          title: album.title,
          url: album.cover,
        ),
      ),
      builder: (context, child) {
        //don't fly a clipped cover back from above the screen
        return HeroMode(
          enabled: scroll.pixels <= pagePadding.top,
          child: child!,
        );
      },
    );
  }
}
