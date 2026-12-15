import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../l10n/localization.dart';
import '../models/album.dart';
import '../models/track.dart';
import '../providers/collection_provider.dart';
import '../services/lyrics_service.dart';
import '../widgets/album_artwork.dart';
import '../widgets/track_list.dart';

class ReadingSession {
  int? last;
  final offsets = <int, double>{};
  final versions = <int, LyricsMatch>{};
}

class BookletScreen extends StatefulWidget {
  final Album album;
  final int start;
  final ReadingSession session;
  const BookletScreen({
    super.key,
    required this.album,
    required this.start,
    required this.session,
  });
  @override
  State<BookletScreen> createState() => _BookletScreenState();
}

class _BookletScreenState extends State<BookletScreen>
    with WidgetsBindingObserver {
  late final prefs = context.read<SharedPreferences>();
  late final api = context.read<LyricsService>();
  late final collection = context.read<CollectionProvider>();
  late final pages = PageController(initialPage: widget.start);
  late int index = widget.start;
  late int size = prefs.getInt('lyricsSize') ?? 1;
  late bool centred = prefs.getBool('lyricsCentre') ?? false;
  late bool awake = prefs.getBool('lyricsAwake') ?? true;
  late Album album = widget.album;
  Track get track => album.tracks[index];
  bool get saved => album.status != null && track.id != null;
  LyricsMatch? match;
  List<LyricsMatch> choices = [];
  bool loading = false, failed = false;
  int request = 0;
  String? cue;
  final scroll = ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    wake(awake);
    load();
  }

  Future<void> wake(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } catch (_) {
      //reading still works on devices without a wake lock
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    wake(awake && state == AppLifecycleState.resumed);
  }

  void remember() {
    if (scroll.hasClients &&
        !loading &&
        !failed &&
        (track.personalLyrics != null || match != null)) {
      widget.session.offsets[index] = scroll.offset;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    wake(false);
    pages.dispose();
    scroll.dispose();
    super.dispose();
  }

  void restoreOffset() {
    final page = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || page != index || !scroll.hasClients) return;
      scroll.jumpTo(
        (widget.session.offsets[page] ?? 0).clamp(
          0,
          scroll.position.maxScrollExtent,
        ),
      );
    });
  }

  Future<void> persist({String? personal, LyricsMatch? version}) async {
    if (!saved) return;
    try {
      await collection.saveLyrics(
        album.id,
        track.id!,
        personal: personal,
        match: version?.id,
        instrumental: version?.instrumental ?? false,
      );
      if (mounted) setState(() => album = collection.findById(album.id)!);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.saveError)));
      }
    }
  }

  Future<void> load({bool alternatives = false}) async {
    final token = ++request;
    final song = track;
    if (alternatives) remember();
    widget.session.last = index;
    setState(() {
      choices = [];
      failed = false;
      match = alternatives ? null : widget.session.versions[index];
      loading = song.personalLyrics == null && match == null;
    });
    if (!loading) {
      restoreOffset();
      return;
    }
    try {
      LyricsMatch? selected;
      List<LyricsMatch> results = [];
      if (!alternatives && song.lyricsId != null) {
        selected = await api.byId(song.lyricsId!);
      }
      if (!mounted || request != token) return;
      if (selected == null) {
        results = await api.search(album, song, all: alternatives);
        if (alternatives) {
          final current = widget.session.versions[index];
          results = {
            for (final e in [?current, ...results]) e.id: e,
          }.values.toList();
        } else {
          selected = api.automatic(results, album, song);
        }
      }
      //ignore late replies when the reader has turned the page
      if (!mounted || request != token) return;
      setState(() {
        loading = false;
        choices = results;
        match = selected;
      });
      if (selected == null && scroll.hasClients) scroll.jumpTo(0);
      if (selected != null) {
        widget.session.versions[index] = selected;
        restoreOffset();
        if (saved && song.lyricsId != selected.id) {
          await persist(version: selected);
        }
      }
    } catch (_) {
      if (mounted && request == token) {
        setState(() {
          loading = false;
          failed = true;
        });
      }
    }
  }

  void change(int next) {
    remember();
    final before = track;
    index = next;
    final disc =
        before.discNumber != null &&
        track.discNumber != null &&
        before.discNumber != track.discNumber;
    final side =
        before.side != null && track.side != null && before.side != track.side;
    cue = disc
        ? context.l10n.changeDisc
        : side
        ? context.l10n.flipSide
        : null;
    load();
  }

  Future<void> pick() async {
    final page = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(context.l10n.trackIndex)),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: TrackList(
                tracks: album.tracks,
                albumArtist: album.artist,
                current: index,
                onPick: (i) => Navigator.pop(context, i),
              ),
            ),
          ),
        ),
      ),
    );
    if (mounted && page != null) pages.jumpToPage(page);
  }

  Future<void> edit() async {
    final l = context.l10n;
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _Editor(original: track.personalLyrics),
    );
    if (!mounted || value == null) return;
    if (value.isEmpty) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.deleteLyrics),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.remove),
            ),
          ],
        ),
      );
      if (!mounted || yes != true) return;
    }
    request++;
    await persist(personal: value.isEmpty ? null : value);
    if (!mounted) return;
    widget.session.offsets.remove(index);
    load();
  }

  void settings() {
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: StatefulBuilder(
            builder: (context, update) {
              void refresh() {
                setState(() {});
                update(() {});
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.fontSize),
                  Wrap(
                    children: [
                      for (final (i, label) in [
                        l.smallText,
                        l.mediumText,
                        l.largeText,
                      ].indexed)
                        Padding(
                          padding: const EdgeInsets.all(4),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: size == i,
                            onSelected: (_) {
                              size = i;
                              prefs.setInt('lyricsSize', i);
                              refresh();
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(l.alignLyrics),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in [false, true])
                        ChoiceChip(
                          label: Text(c ? l.centerText : l.leftText),
                          selected: centred == c,
                          onSelected: (_) {
                            centred = c;
                            prefs.setBool('lyricsCentre', c);
                            refresh();
                          },
                        ),
                    ],
                  ),
                  SwitchListTile(
                    title: Text(l.stayAwake),
                    value: awake,
                    onChanged: (v) {
                      awake = v;
                      wake(v);
                      prefs.setBool('lyricsAwake', v);
                      refresh();
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget cover(double width) => SizedBox.square(
    dimension: width,
    child: AlbumArtwork(
      albumId: album.id,
      title: album.title,
      url: album.cover,
    ),
  );
  String time(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Widget reading() {
    final l = context.l10n;
    final theme = Theme.of(context);
    final gold = theme.colorScheme.primary;
    final personal = track.personalLyrics;
    final music = personal == null && match?.instrumental == true;
    final position = [
      if (track.discNumber != null) 'LP ${track.discNumber}',
      if (track.side != null) l.side(track.side!),
      track.position ?? '${index + 1}',
    ].join(' · ');
    final heading = Column(
      crossAxisAlignment: music
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          track.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: music ? TextAlign.center : null,
        ),
        Text(track.artist ?? album.artist),
        const SizedBox(height: 5),
        Text(position, style: TextStyle(color: gold)),
      ],
    );
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (n) {
        if (scroll.hasClients && scroll.positions.length == 1) remember();
        return false;
      },
      child: SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cue != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  cue!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: gold),
                ),
              ),
            if (music) ...[
              Center(child: cover(224)),
              const SizedBox(height: 18),
              heading,
              const SizedBox(height: 30),
              Icon(Icons.music_note, color: gold, size: 46),
              Text(l.instrumental, textAlign: TextAlign.center),
              if (track.durationMs != null)
                Text(
                  time((track.durationMs! / 1000).round()),
                  textAlign: TextAlign.center,
                ),
            ] else ...[
              Row(
                children: [
                  cover(76),
                  const SizedBox(width: 16),
                  Expanded(child: heading),
                  if (personal == null && match != null)
                    IconButton(
                      onPressed: () => load(alternatives: true),
                      tooltip: l.another,
                      icon: const Icon(Icons.library_music_outlined),
                    ),
                ],
              ),
              Divider(height: 36, color: gold.withValues(alpha: .5)),
              if (personal != null || match != null)
                Text(
                  personal ?? match!.text,
                  textAlign: centred ? TextAlign.center : TextAlign.left,
                  style: TextStyle(
                    fontSize: [16.0, 19.0, 23.0][size],
                    height: 1.55,
                  ),
                )
              else if (loading)
                const LinearProgressIndicator()
              else if (choices.isNotEmpty) ...[
                if (widget.session.versions.containsKey(index))
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => load(),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(l.cancel),
                    ),
                  ),
                Text(l.chooseLyrics, style: theme.textTheme.titleMedium),
                for (final entry in choices)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    selected: widget.session.versions[index]?.id == entry.id,
                    title: Text(entry.title),
                    subtitle: Text(
                      [
                        entry.artist,
                        entry.album,
                        if (entry.seconds != null) time(entry.seconds!),
                        if (entry.instrumental) l.instrumental,
                        '#${entry.id}',
                      ].join(' · '),
                    ),
                    trailing: Icon(
                      widget.session.versions[index]?.id == entry.id
                          ? Icons.check
                          : Icons.chevron_right,
                    ),
                    onTap: () async {
                      widget.session.versions[index] = entry;
                      widget.session.offsets.remove(index);
                      setState(() => match = entry);
                      restoreOffset();
                      if (saved) await persist(version: entry);
                    },
                  ),
              ] else ...[
                Text(failed ? l.lyricsError : l.missingLyrics),
                TextButton(onPressed: () => load(), child: Text(l.retry)),
              ],
            ],
            const SizedBox(height: 20),
            if (personal != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: edit,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l.myLyrics),
                ),
              )
            else if (match != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: source,
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('LRCLIB'),
                ),
              )
            else if (!loading) ...[
              if (choices.isEmpty && widget.session.versions.containsKey(index))
                TextButton(onPressed: () => load(), child: Text(l.cancel)),
              const Text('LRCLIB'),
              if (saved) TextButton(onPressed: edit, child: Text(l.addLyrics)),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> source() async {
    final uri = match?.source;
    if (uri == null) return;
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.lyricsError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final count = album.tracks.length;
    Widget turn(int step, String label) {
      final next = index + step;
      return TextButton(
        onPressed: next < 0 || next >= count
            ? null
            : () => pages.animateToPage(
                next,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
              ),
        child: Text(label),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.booklet, maxLines: 1, overflow: TextOverflow.ellipsis),
        titleSpacing: 0,
        actions: [
          IconButton(
            tooltip: l.fontSize,
            onPressed: settings,
            icon: const Icon(Icons.text_fields),
          ),
          IconButton(
            tooltip: l.trackIndex,
            onPressed: pick,
            icon: const Icon(Icons.format_list_numbered),
          ),
          if (saved || match != null || choices.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (key) {
                if (key == 'edit') edit();
                if (key == 'other') load(alternatives: true);
                if (key == 'source') source();
              },
              itemBuilder: (_) => [
                if (saved)
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(
                      track.personalLyrics == null ? l.addLyrics : l.editLyrics,
                    ),
                  ),
                if (track.personalLyrics == null) ...[
                  PopupMenuItem(value: 'other', child: Text(l.another)),
                  if (match != null)
                    PopupMenuItem(value: 'source', child: Text(l.sourceLink)),
                ],
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: pages,
                itemCount: count,
                onPageChanged: change,
                itemBuilder: (_, i) => i == index
                    ? reading()
                    : Center(child: Text(album.tracks[i].title)),
              ),
            ),
            const Divider(height: 1),
            Row(
              children: [
                Expanded(child: turn(-1, l.prevSong)),
                Text('${index + 1} / $count'),
                Expanded(child: turn(1, l.nextSong)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Editor extends StatefulWidget {
  final String? original;
  const _Editor({this.original});
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final text = TextEditingController(text: widget.original);
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l.myLyrics),
      content: SizedBox(
        width: 400,
        child: TextField(
          controller: text,
          minLines: 4,
          maxLines: 12,
          autofocus: true,
          onChanged: (_) => setState(() {}),
        ),
      ),
      actions: [
        if (widget.original != null)
          IconButton(
            tooltip: l.remove,
            onPressed: () => Navigator.pop(context, ''),
            icon: const Icon(Icons.delete_outline),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: text.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, text.text.trim()),
          child: Text(l.save),
        ),
      ],
    );
  }
}
