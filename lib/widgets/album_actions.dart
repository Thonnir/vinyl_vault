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

Future<bool?> showRemovalDialog(
  BuildContext context,
  Album album,
) => showDialog<bool>(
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
        if (album.tracks.any((t) => t.personalLyrics != null))
          Text(
            '${context.l10n.lyricsCount}: ${album.tracks.where((t) => t.personalLyrics != null).length}',
          ),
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

Future<void> showAlbumActions(
  BuildContext context,
  Album album, {
  Offset? anchor,
}) async {
  final box = context.findRenderObject()! as RenderBox;
  final point =
      anchor ??
      box.localToGlobal(Offset(box.size.width / 2, box.size.width / 2));
  final screen = MediaQuery.sizeOf(context);
  final alignment = FractionalOffset(
    (point.dx / screen.width).clamp(0.0, 1.0),
    (point.dy / screen.height).clamp(0.0, 1.0),
  );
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
    barrierColor: Colors.black45,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final theme = Theme.of(context);
        Widget item(IconData icon, String label, _Action value) {
          final colour = value == _Action.remove
              ? theme.colorScheme.error
              : null;
          return ListTile(
            minTileHeight: 48,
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

        //only the panel catches taps, leaving the rest for dismissal
        return Padding(
          padding: const EdgeInsets.all(14),
          child: Align(
            alignment: alignment,
            child: SizedBox(
              width: 306,
              key: const ValueKey('albumMenu'),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Material(
                    color: theme.colorScheme.surfaceContainerHigh.withValues(
                      alpha: .90,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  _cover(album, 60),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          album.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium,
                                        ),
                                        Text(
                                          album.artist,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Tooltip(
                                    message: MaterialLocalizations.of(context)
                                        .closeButtonTooltip,
                                    child: const Padding(
                                      padding: EdgeInsets.all(6),
                                      child: Icon(Icons.close, size: 20),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
                  ),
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
