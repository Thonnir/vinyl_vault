import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
import '../models/album.dart';
import '../providers/collection_provider.dart';
import '../screens/album_form_screen.dart';
import '../services/music_api_service.dart';
import 'album_artwork.dart';
import 'rating_stars.dart';

Widget _cover(Album album, double size) => SizedBox.square(
  dimension: size,
  child: AlbumArtwork(albumId: album.id, title: album.title, url: album.cover),
);

Future<bool?> showRemovalDialog(BuildContext context, Album album) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.l10n.removeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _cover(album, 96),
            const SizedBox(height: 8),
            Text(album.artist, style: Theme.of(context).textTheme.titleMedium),
            Text(context.l10n.removeQuestion(album.title)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              context.l10n.remove,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

enum _Action { favourite, rate, edit, move, remove, own, wish }

Future<void> showAlbumActions(BuildContext context, Album album) async {
  FocusScope.of(context).unfocus();
  HapticFeedback.mediumImpact();
  final collection = context.read<CollectionProvider>();
  final strings = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final owned = album.status == AlbumStatus.owned;
  var ratingOpen = false;
  int? rating;
  final action = await showDialog<_Action>(
    context: context,
    barrierColor: Colors.black38,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final theme = Theme.of(context);
        Widget item(IconData icon, String label, _Action value) {
          final colour = value == _Action.remove
              ? theme.colorScheme.error
              : null;
          return ListTile(
            leading: Icon(icon, color: colour),
            title: Text(label, style: TextStyle(color: colour)),
            onTap: () {
              if (value == _Action.rate) {
                update(() => ratingOpen = !ratingOpen);
              } else {
                Navigator.pop(context, value);
              }
            },
          );
        }

        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: 336,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _cover(
                      album,
                      (MediaQuery.sizeOf(context).height * .29)
                          .clamp(120, 260)
                          .toDouble(),
                    ),
                    const SizedBox(height: 16),
                    Material(
                      borderRadius: BorderRadius.circular(22),
                      clipBehavior: Clip.antiAlias,
                      color: theme.colorScheme.surfaceContainerHigh,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            title: Text(
                              album.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: Text(album.artist),
                          ),
                          const Divider(height: 1),
                          if (album.status == null) ...[
                            item(Icons.add, strings.addOwned, _Action.own),
                            item(
                              Icons.bookmark_add_outlined,
                              strings.addWanted,
                              _Action.wish,
                            ),
                          ] else ...[
                            if (owned) ...[
                              item(
                                album.isFavourite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                album.isFavourite
                                    ? strings.unfavourite
                                    : strings.favourite,
                                _Action.favourite,
                              ),
                              item(
                                Icons.star_outline,
                                strings.rating,
                                _Action.rate,
                              ),
                              if (ratingOpen)
                                RatingStars(
                                  rating: album.rating,
                                  onChanged: (value) {
                                    rating = value;
                                    Navigator.pop(context, _Action.rate);
                                  },
                                ),
                            ] else
                              item(
                                Icons.add_circle_outline,
                                strings.moveOwned,
                                _Action.move,
                              ),
                            item(
                              Icons.edit_outlined,
                              strings.editAlbum,
                              _Action.edit,
                            ),
                            const Divider(height: 1),
                            item(
                              Icons.delete_outline,
                              owned
                                  ? strings.removeOwned
                                  : strings.removeWanted,
                              _Action.remove,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
  if (!context.mounted || action == null) return;
  try {
    switch (action) {
      case _Action.favourite:
        await collection.toggleFavourite(album.id);
      case _Action.rate:
        await collection.setRating(album.id, rating);
      case _Action.edit:
        await Navigator.push(
          context,
          MaterialPageRoute<String>(
            builder: (_) => AlbumFormScreen(album: album),
          ),
        );
      case _Action.move:
        await collection.moveToCollection(album.id);
      case _Action.remove:
        if (await showRemovalDialog(context, album) == true &&
            context.mounted) {
          await collection.remove(album.id);
        }
      case _Action.own:
      case _Action.wish:
        //search results only have basic info, fetch the tracks before saving
        final api = context.read<MusicApiService>();
        final Album release;
        try {
          release = await api.lookup(album.id);
        } catch (_) {
          if (context.mounted) {
            messenger.showSnackBar(
              SnackBar(content: Text(strings.releaseError)),
            );
          }
          return;
        }
        if (!context.mounted) return;
        await collection.add(
          release,
          action == _Action.own ? AlbumStatus.owned : AlbumStatus.wanted,
        );
        if (messenger.mounted) {
          messenger.showSnackBar(SnackBar(content: Text(strings.saved)));
        }
    }
  } catch (_) {
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(strings.saveError)));
    }
  }
}
