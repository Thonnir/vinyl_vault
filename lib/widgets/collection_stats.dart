import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../models/album.dart';

class CollectionStats extends StatelessWidget {
  final List<Album> albums;
  const CollectionStats({super.key, required this.albums});

  @override
  Widget build(BuildContext context) {
    final artists = albums.map((a) => a.artist.trim().toLowerCase()).toSet();
    final known = albums.every((a) => a.vinylCount != null);
    final records = albums.fold(0, (sum, a) => sum + (a.vinylCount ?? 0));
    //show the known total even if one album is missing its count
    final total = known
        ? records.toString()
        : (records == 0 ? '—' : '$records+');
    final stats = {
      context.l10n.albums: albums.length.toString(),
      context.l10n.records: total,
      context.l10n.artists: artists.length.toString(),
      context.l10n.favourites: albums
          .where((a) => a.isFavourite)
          .length
          .toString(),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth < MediaQuery.textScalerOf(context).scale(296)
            ? 2
            : 4;
        return Wrap(
          runSpacing: 12,
          children: [
            for (final item in stats.entries)
              SizedBox(
                width: constraints.maxWidth / columns,
                child: Column(
                  children: [
                    Text(
                      item.value,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Text(
                      item.key,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
