import 'package:flutter/material.dart';

import '../models/album.dart';
import 'album_artwork.dart';

class AlbumCard extends StatelessWidget {
  final Album album;
  const AlbumCard({super.key, required this.album});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlbumArtwork(title: album.title),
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
                semanticLabel: 'Obľúbené',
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
    );
  }
}
