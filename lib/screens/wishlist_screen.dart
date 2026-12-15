import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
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
        title: Text(context.l10n.wishlist),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filled(
              tooltip: context.l10n.addAlbum,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const DiscoverScreen(destination: AlbumStatus.wanted),
                ),
              ),
              icon: Icon(
                Icons.add,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ],
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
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
                context.l10n.emptyWishlist,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(context.l10n.wishlistHint, textAlign: TextAlign.center),
            ] else
              AlbumGrid(albums: wanted),
          ],
        ),
      ),
    );
  }
}
