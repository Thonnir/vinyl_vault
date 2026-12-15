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
    final gold = Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withValues(alpha: .21)),
        gradient: const LinearGradient(
          colors: [Color(0xff28241e), Color(0xff31291f), Color(0xff493623)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: LayoutBuilder(
          builder: (context, area) {
            final columns =
                area.maxWidth < MediaQuery.textScalerOf(context).scale(296)
                ? 2
                : 4;
            return Wrap(
              runSpacing: 10,
              children: [
                for (final item in stats.entries)
                  SizedBox(
                    width: area.maxWidth / columns,
                    child: Column(
                      children: [
                        Text(
                          item.value,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: gold,
                            height: 1.15,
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
        ),
      ),
    );
  }
}
