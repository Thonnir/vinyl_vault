import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/collection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/album_card.dart';
import '../widgets/collection_stats.dart';

import 'album_detail_screen.dart';
import 'discover_screen.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    final albums = collection.owned;
    final query = search.text.trim().toLowerCase();
    final visible = albums.where(
      (album) =>
          album.artist.toLowerCase().contains(query) ||
          album.title.toLowerCase().contains(query),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Vinyl Vault')),
      floatingActionButton: collection.loadFailed
          ? null
          : FloatingActionButton(
              tooltip: 'Pridať album',
              onPressed: () {
                FocusScope.of(context).unfocus();
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const DiscoverScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            ),
      body: SafeArea(
        child: ListView(
          padding: pagePadding.copyWith(bottom: 88),
          children: [
            if (collection.loadFailed)
              const Text(
                'Zbierku sa nepodarilo načítať. Uložené údaje zostali nezmenené.',
              )
            else if (albums.isEmpty)
              const Text(
                'Zbierka je zatiaľ prázdna.',
                textAlign: TextAlign.center,
              )
            else ...[
              CollectionStats(albums: albums),
              const SizedBox(height: 24),
              TextField(
                controller: search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Hľadať v zbierke',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Vymazať vyhľadávanie',
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(search.clear),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              if (visible.isEmpty)
                const Text(
                  'Nenašli sa žiadne albumy.',
                  textAlign: TextAlign.center,
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    //leave space between the covers when calculating their width
                    const gap = 16.0;
                    final columns = max(2, (constraints.maxWidth + gap) ~/ 184);
                    final width =
                        (constraints.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: 20,
                      children: [
                        for (final album in visible)
                          SizedBox(
                            width: width,
                            child: AlbumCard(
                              album: album,
                              onTap: () {
                                FocusScope.of(context).unfocus();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        AlbumDetailScreen(albumId: album.id),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}
