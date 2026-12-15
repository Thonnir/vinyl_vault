import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
import '../widgets/album_actions.dart';
import '../models/album.dart';
import '../models/music_release.dart';
import '../providers/collection_provider.dart';
import '../services/music_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/album_artwork.dart';
import 'album_detail_screen.dart';
import 'album_form_screen.dart';

class DiscoverScreen extends StatefulWidget {
  final AlbumStatus destination;
  const DiscoverScreen({super.key, this.destination = AlbumStatus.owned});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final input = TextEditingController();
  List<List<MusicRelease>> groups = [];
  bool loading = false;
  bool failed = false;
  String? message;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> search() async {
    final query = input.text.trim();
    if (loading) return;
    if (query.isEmpty) {
      setState(() {
        groups = [];
        failed = false;
        message = context.l10n.enterSearch;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      loading = true;
      failed = false;
      message = null;
      groups = [];
    });
    try {
      final results = await context.read<MusicApiService>().search(query);
      if (!mounted) return;
      //group different editions of the same album
      final albums = <String, List<MusicRelease>>{};
      for (final release in results) {
        (albums[release.groupId] ??= []).add(release);
      }
      groups = albums.values.toList();
      if (groups.isEmpty) message = context.l10n.noReleases;
    } catch (error) {
      if (!mounted) return;
      failed = true;
      message = error is MusicBrainzBusy
          ? context.l10n.serverBusy
          : context.l10n.searchFailed;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String editionLabel(MusicRelease release) => [
    if (release.album.releaseYear != null) release.album.releaseYear,
    if (release.country?.isNotEmpty == true) release.country,
    '${release.album.vinylCount} LP',
  ].join(' · ');

  String editionInfo(MusicRelease release) => [
    if (release.edition?.isNotEmpty == true) release.edition,
    if (release.catalogueNumber?.isNotEmpty == true) release.catalogueNumber,
  ].join(' · ');

  Future<void> openAlbum(List<MusicRelease> releases, {Offset? anchor}) async {
    FocusScope.of(context).unfocus();
    final collection = context.read<CollectionProvider>();
    final release = releases.length == 1
        ? releases.first
        : await showModalBottomSheet<MusicRelease>(
            context: context,
            showDragHandle: true,
            builder: (context) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: pagePadding,
                    child: Text(
                      context.l10n.chooseEdition,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  for (final item in releases)
                    ListTile(
                      title: Text(editionLabel(item)),
                      subtitle: editionInfo(item).isNotEmpty
                          ? Text(editionInfo(item))
                          : null,
                      trailing: collection.findById(item.album.id) != null
                          ? Icon(
                              Icons.check_circle,
                              semanticLabel: context.l10n.saved,
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pop(context, item),
                    ),
                ],
              ),
            ),
          );
    if (!mounted || release == null) return;
    final id = release.album.id;
    if (anchor != null) {
      await showAlbumActions(
        context,
        collection.findById(id) ??
            release.album.copyWith(
              artworkUrl: 'https://coverartarchive.org/release/$id/front-250',
            ),
        anchor: anchor,
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => collection.findById(id) == null
            ? _ReleasePreview(id: id)
            : AlbumDetailScreen(albumId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.discover),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(context.l10n.addManually),
            onPressed: () async {
              FocusScope.of(context).unfocus();
              final id = await Navigator.push(
                context,
                MaterialPageRoute<String>(
                  builder: (_) =>
                      AlbumFormScreen(destination: widget.destination),
                ),
              );
              if (id == null || !context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => AlbumDetailScreen(albumId: id),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: pagePadding,
                child: TextField(
                  controller: input,
                  readOnly: loading,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => search(),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchHint,
                    suffixIcon: IconButton(
                      tooltip: context.l10n.search,
                      onPressed: loading ? null : search,
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
              ),
            ),
            if (loading || groups.isEmpty)
              SliverFillRemaining(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : _SearchMessage(
                        message: message ?? context.l10n.discoverHint,
                        retry: failed ? search : null,
                      ),
              )
            else
              SliverList.builder(
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final releases = groups[index];
                  final album = releases.first.album;
                  final saved = releases.any(
                    (item) => collection.findById(item.album.id) != null,
                  );
                  return Builder(
                    builder: (context) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: SizedBox.square(
                        dimension: 54,
                        child: AlbumArtwork(
                          title: album.title,
                          url:
                              'https://coverartarchive.org/release/${album.id}/front-250',
                        ),
                      ),
                      title: Text(album.title),
                      subtitle: Text(
                        [
                          album.artist,
                          if (releases.length == 1)
                            editionLabel(releases.first)
                          else ...[
                            if (album.releaseYear != null) album.releaseYear,
                            context.l10n.editions(releases.length),
                          ],
                        ].join(' · '),
                      ),
                      trailing: saved
                          ? Icon(
                              Icons.check_circle,
                              semanticLabel: context.l10n.saved,
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () => openAlbum(releases),
                      onLongPress: () {
                        final row = context.findRenderObject()! as RenderBox;
                        openAlbum(
                          releases,
                          anchor: row.localToGlobal(
                            Offset(40, row.size.height / 2),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ReleasePreview extends StatefulWidget {
  final String id;
  const _ReleasePreview({required this.id});

  @override
  State<_ReleasePreview> createState() => _ReleasePreviewState();
}

class _ReleasePreviewState extends State<_ReleasePreview> {
  late Future<Album> lookup = context.read<MusicApiService>().lookup(widget.id);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Album>(
      future: lookup,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return AlbumDetailScreen(albumId: widget.id, preview: snapshot.data);
        }
        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.details)),
          body: Center(
            child: snapshot.hasError
                ? _SearchMessage(
                    message: context.l10n.releaseError,
                    retry: () => setState(() {
                      lookup = context.read<MusicApiService>().lookup(
                        widget.id,
                      );
                    }),
                  )
                : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}

class _SearchMessage extends StatelessWidget {
  final String message;
  final VoidCallback? retry;
  const _SearchMessage({required this.message, this.retry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: pagePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (retry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: retry,
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
