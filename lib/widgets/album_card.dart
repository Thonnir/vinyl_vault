import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../widgets/album_actions.dart';
import '../models/album.dart';
import 'album_artwork.dart';

class AlbumCard extends StatelessWidget {
  final Album album;
  final VoidCallback onTap;

  const AlbumCard({super.key, required this.album, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      onLongPress: () => showAlbumActions(context, album),
      //keep the grid clear while the cover moves to the detail screen
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: album.id,
            //keep the cover square while it moves
            createRectTween: (start, end) => RectTween(begin: start, end: end),
            child: AlbumArtwork(
              albumId: album.id,
              title: album.title,
              url: album.cover,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  album.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (album.isFavourite)
                Icon(
                  Icons.favorite,
                  size: 16,
                  color: theme.colorScheme.primary,
                  semanticLabel: context.l10n.favourites,
                ),
            ],
          ),
          Text(
            [
              album.artist,
              if (album.releaseYear != null) album.releaseYear,
            ].join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
