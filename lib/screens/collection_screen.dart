import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
import '../models/collection_view.dart';
import '../providers/collection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/album_grid.dart';
import '../widgets/collection_filters.dart';
import '../widgets/collection_stats.dart';

import 'settings_screen.dart';
import 'wishlist_screen.dart';
import 'discover_screen.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final search = TextEditingController();

  late CollectionView view = CollectionView(
    sort: context.read<CollectionProvider>().sortOrder,
  );

  Future<void> showFilters() async {
    FocusScope.of(context).unfocus();
    final collection = context.read<CollectionProvider>();
    final result = await showModalBottomSheet<CollectionView>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) =>
          CollectionFilters(current: view, albums: collection.owned),
    );
    if (!mounted || result == null) return;
    final changed = view.sort != result.sort;
    setState(() => view = result);
    if (!changed) return;
    try {
      if (!await collection.saveSort(result.sort)) {
        throw StateError('Sort not saved');
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.sortError)));
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    final albums = collection.owned;
    final visible = view.apply(albums, query: search.text);
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Vinyl Vault'),
        ),
        actions: [
          if (!collection.loadFailed)
            IconButton(
              tooltip: context.l10n.wishlist,
              icon: Icon(
                collection.wanted.isEmpty
                    ? Icons.bookmark_border
                    : Icons.bookmark,
              ),
              onPressed: () {
                //hide the keyboard before the wishlist transition starts
                FocusManager.instance.primaryFocus?.unfocus();
                SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const WishlistScreen(),
                  ),
                );
              },
            ),
          IconButton(
            tooltip: context.l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              final replaced = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              if (!mounted || replaced != true) return;
              search.clear();
              setState(() => view = CollectionView(sort: view.sort));
            },
          ),
          if (!collection.loadFailed)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filled(
                tooltip: context.l10n.addAlbum,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const DiscoverScreen(),
                    ),
                  );
                },
                icon: Icon(
                  Icons.add,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: pagePadding,
          children: [
            if (collection.loadFailed)
              Text(context.l10n.loadError)
            else if (albums.isEmpty)
              Text(context.l10n.emptyCollection, textAlign: TextAlign.center)
            else ...[
              CollectionStats(albums: albums),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: context.l10n.searchCollection,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: context.l10n.clearSearch,
                                icon: const Icon(Icons.clear),
                                onPressed: () => setState(search.clear),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: context.l10n.sortAndFilter,
                    icon: Icon(
                      Icons.tune,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: showFilters,
                  ),
                ],
              ),
              if (view.filtered || view.sort != AlbumSort.artist)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          [
                            if (view.sort != AlbumSort.artist)
                              sortLabels(context)[view.sort],
                            if (view.favouritesOnly) context.l10n.favourites,
                            if (view.artist != null) view.artist,
                            if (view.genre != null) view.genre,
                          ].join(' · '),
                        ),
                      ),
                      if (view.filtered)
                        IconButton(
                          tooltip: context.l10n.clearFilters,
                          onPressed: () => setState(
                            () => view = CollectionView(sort: view.sort),
                          ),
                          icon: const Icon(Icons.filter_alt_off_outlined),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              if (visible.isEmpty)
                Text(context.l10n.noAlbums, textAlign: TextAlign.center)
              else
                AlbumGrid(albums: visible),
            ],
          ],
        ),
      ),
    );
  }
}
