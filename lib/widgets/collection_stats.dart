import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../models/album.dart';
import '../screens/album_detail_screen.dart';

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
    final colours = Theme.of(context).colorScheme;
    final gold = colours.primary;
    final shuffle = Tooltip(
      message: context.l10n.randomAlbum,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          FocusScope.of(context).unfocus();
          final album = albums[Random().nextInt(albums.length)];
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => AlbumDetailScreen(albumId: album.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                painter: const _Vinyl(),
                child: SizedBox.square(
                  dimension: 72,
                  child: Center(
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: gold,
                      child: Icon(
                        Icons.shuffle_rounded,
                        size: 20,
                        color: colours.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.randomAlbum,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withValues(alpha: .21)),
        gradient: const LinearGradient(
          colors: [Color(0xff28241e), Color(0xff31291f), Color(0xff493623)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
          final narrow = box.maxWidth < 280 * scale;
          final columns = box.maxWidth > 540 * scale ? 4 : 2;
          final counts = LayoutBuilder(
            builder: (_, area) => Wrap(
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
            ),
          );
          return Padding(
            padding: const EdgeInsets.all(8),
            child: narrow
                ? Column(children: [counts, const Divider(), shuffle])
                : Row(
                    children: [
                      Expanded(child: counts),
                      SizedBox(width: 108 * scale, child: shuffle),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _Vinyl extends CustomPainter {
  const _Vinyl();

  @override
  void paint(Canvas canvas, Size size) {
    final disc = Offset.zero & size;
    const sheen = SweepGradient(
      colors: [
        Color(0xff101010),
        Color(0xff41403e),
        Color(0xff090909),
        Color(0xff101010),
        Color(0xff41403e),
        Color(0xff090909),
        Color(0xff101010),
      ],
    );
    canvas.drawShadow(Path()..addOval(disc), Colors.black, 4, false);
    canvas.drawCircle(
      disc.center,
      size.width / 2,
      Paint()..shader = sheen.createShader(disc),
    );
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .5
      ..color = Colors.white24;
    for (double r = 18; r <= 36; r += 2) {
      canvas.drawCircle(disc.center, r, groove);
    }
  }

  @override
  bool shouldRepaint(_Vinyl oldDelegate) => false;
}
