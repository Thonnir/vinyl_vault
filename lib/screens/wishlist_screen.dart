import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/album.dart';
import '../providers/collection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/album_grid.dart';
import 'discover_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wanted = context.watch<CollectionProvider>().wanted;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zoznam želaní'),
        leading: IconButton(
          tooltip: 'Späť',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Pridať album',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) =>
                const DiscoverScreen(destination: AlbumStatus.wanted),
          ),
        ),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: ListView(
          padding: pagePadding.copyWith(bottom: 88),
          children: [
            if (wanted.isEmpty) ...[
              const SizedBox(height: 48),
              Icon(
                Icons.bookmark_border,
                color: Theme.of(context).colorScheme.primary,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Zoznam želaní je prázdny.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Cez tlačidlo + vyhľadajte album, ktorý si chcete kúpiť.',
                textAlign: TextAlign.center,
              ),
            ] else
              AlbumGrid(albums: wanted),
          ],
        ),
      ),
    );
  }
}
