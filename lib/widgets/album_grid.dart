import 'dart:math';

import 'package:flutter/material.dart';

import '../models/album.dart';
import '../screens/album_detail_screen.dart';
import 'album_card.dart';

class AlbumGrid extends StatelessWidget {
  final Iterable<Album> albums;

  const AlbumGrid({super.key, required this.albums});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        //leave space between the covers when calculating their width
        const gap = 16.0;
        final columns = max(2, (constraints.maxWidth + gap) ~/ 184);
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 20,
          children: [
            for (final album in albums)
              SizedBox(
                width: width,
                child: AlbumCard(
                  album: album,
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => AlbumDetailScreen(albumId: album.id),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
