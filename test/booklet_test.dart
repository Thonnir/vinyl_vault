import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/l10n/app_localizations.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/track.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/screens/album_detail_screen.dart';
import 'package:vinyl_vault/services/backup_service.dart';
import 'package:vinyl_vault/services/lyrics_service.dart';
import 'package:vinyl_vault/services/storage_service.dart';

void main() {
  const song = Track(
    id: 'a',
    title: 'Dawn',
    artist: 'Trio',
    position: 'A1',
    discNumber: 1,
  );
  final album = Album(
    id: 'album',
    title: 'Light',
    artist: 'Various',
    status: AlbumStatus.wanted,
    tracks: [
      song,
      const Track(
        id: 'b',
        title: 'Dusk',
        position: 'L1',
        discNumber: 6,
        durationMs: 96000,
      ),
    ],
  );
  final row = {
    'id': 7,
    'artistName': 'Trio',
    'trackName': 'Dawn',
    'albumName': 'Light',
    'plainLyrics': 'One\n\nTwo',
  };
  late SharedPreferences prefs;
  late CollectionProvider library;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    await storage.save([album]);
    library = CollectionProvider(storage);
  });

  test(
    'only select a unique recording, with a fallback outside the release',
    () async {
      final api = LyricsService(
        MockClient((request) async {
          expect(request.headers['user-agent'], contains('Vinyl Vault'));
          expect(request.url.queryParameters['artist_name'], 'Trio');
          return http.Response(
            request.url.queryParameters.containsKey('album_name')
                ? '[]'
                : jsonEncode([row]),
            200,
          );
        }),
      );
      final results = await api.search(album, song);
      expect(api.automatic(results, album, song)?.text, 'One\n\nTwo');
      expect(api.automatic([...results, ...results], album, song)?.id, 7);
      final compilation = Album(
        id: 'p',
        title: 'Persona 5 Megamix',
        artist: 'Various',
      );
      final versions = [
        LyricsMatch({...row, 'albumName': 'Persona 3 Soundtrack'}),
        LyricsMatch({
          ...row,
          'albumName': 'Persona 5 Vinyl Soundtrack',
          'id': 10,
        }),
        LyricsMatch({...row, 'albumName': 'Persona 5 Megamix Live', 'id': 11}),
      ];
      expect(api.automatic(versions, compilation, song)?.id, 10);
      expect(
        api.automatic(
          [
            LyricsMatch({...row, 'trackName': 'Dawn (live)'}),
          ],
          album,
          song,
        ),
        isNull,
      );
      expect(
        api.automatic(
          [
            LyricsMatch({...row, 'duration': 95}),
          ],
          album,
          const Track(title: 'Dawn', artist: 'Trio', durationMs: 120000),
        ),
        isNull,
      );
      expect(
        LyricsMatch({
          ...row,
          'plainLyrics': null,
          'syncedLyrics': '[00:01.00]Test\n\n[00:04.20]End',
        }).text,
        'Test\n\nEnd',
      );
    },
  );

  test(
    'personal lyrics survive a move and private backup by release and track',
    () async {
      await library.add(
        Album(id: 'other', title: 'Light', artist: 'Trio', tracks: [song]),
        AlbumStatus.owned,
      );
      await library.saveLyrics('album', 'a', match: 7);
      await library.saveLyrics('album', 'a', personal: 'Private');
      await library.moveToCollection('album');
      final bytes = await library.exportBackup();
      expect(utf8.decode(bytes), isNot(contains('plainLyrics')));
      await library.clearLists();
      await library.restoreBackup(await CollectionBackup.read(bytes, null));
      expect(library.findById('album')!.tracks.first.personalLyrics, 'Private');
      expect(library.findById('other')!.tracks.first.personalLyrics, isNull);
      await library.saveLyrics('album', 'a', personal: null);
      expect(library.findById('album')!.tracks.first.lyricsId, 7);
      expect(library.findById('album')!.tracks.first.personalLyrics, isNull);
    },
  );

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> open(WidgetTester t, MockClient client) async {
    library = CollectionProvider(StorageService(prefs));
    await t.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: prefs),
          Provider.value(value: LyricsService(client)),
          ChangeNotifierProvider.value(value: library),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AlbumDetailScreen(albumId: 'album'),
        ),
      ),
    );
    await tap(t, find.text('Dawn'));
  }

  testWidgets(
    'only fetch opened pages, jump to side L and return to disc one',
    (t) async {
      var calls = 0;
      await open(
        t,
        MockClient((request) async {
          calls++;
          final first = request.url.queryParameters['track_name'] == 'Dawn';
          if (first) return http.Response(jsonEncode([row]), 200);
          expect(request.url.path, '/api/get');
          expect(request.url.queryParameters['duration'], '96');
          return http.Response(
            jsonEncode({
              ...row,
              'trackName': 'Dusk',
              'id': 8,
              'artistName': 'Various',
              'duration': 96,
              'instrumental': true,
              'plainLyrics': null,
            }),
            200,
          );
        }),
      );
      expect(calls, 1);
      expect(find.text('One\n\nTwo'), findsOneWidget);
      await tap(t, find.byTooltip('Track index'));
      await tap(t, find.text('6'));
      await tap(t, find.text('Dusk'));
      expect(find.text('Instrumental'), findsOneWidget);
      expect(find.text('Change the record'), findsOneWidget);
      expect(calls, 2);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Dawn'), findsOneWidget);
      expect(find.text('Dusk'), findsNothing);
      await tap(t, find.text('Lyrics'));
      expect(find.text('Instrumental'), findsOneWidget);
      await t.drag(find.byType(PageView), const Offset(650, 0));
      await t.pumpAndSettle();
      expect(find.text('One\n\nTwo'), findsOneWidget);
      expect(calls, 2);
    },
  );

  testWidgets(
    'choose a version and restore it after deleting a personal entry',
    (t) async {
      await open(
        t,
        MockClient(
          (_) async => http.Response(
            jsonEncode([
              row,
              {...row, 'id': 12, 'plainLyrics': 'Selected version'},
            ]),
            200,
          ),
        ),
      );
      expect(find.text('One\n\nTwo'), findsOneWidget);
      await tap(t, find.byTooltip('Find another version'));
      await tap(t, find.textContaining('#12'));
      expect(find.text('Selected version'), findsOneWidget);
      expect(library.findById('album')!.tracks.first.lyricsId, 12);
      await tap(t, find.byType(PopupMenuButton<String>));
      await tap(t, find.text('Add personal lyrics'));
      await t.enterText(find.byType(TextField), 'Own version');
      await t.pumpAndSettle();
      await tap(t, find.text('Save'));
      expect(find.text('Own version'), findsOneWidget);
      await tap(t, find.text('Personal lyrics'));
      await tap(t, find.byIcon(Icons.delete_outline));
      await tap(t, find.text('Remove'));
      expect(find.text('Selected version'), findsOneWidget);
      expect(library.findById('album')!.tracks.first.personalLyrics, isNull);
      final backup = utf8.decode(await library.exportBackup());
      expect(backup, isNot(contains('Selected version')));
    },
  );

  testWidgets(
    'saved personal text opens offline without calling the provider',
    (t) async {
      library = CollectionProvider(StorageService(prefs));
      await library.saveLyrics('album', 'a', personal: 'Only local');
      var calls = 0;
      await open(
        t,
        MockClient((_) async {
          calls++;
          return http.Response('', 503);
        }),
      );
      expect(find.text('Only local'), findsOneWidget);
      expect(calls, 0);
    },
  );

  testWidgets('retry errors, distinguish no match and edit offline', (t) async {
    var offline = true;
    await open(
      t,
      MockClient((request) async => http.Response('[]', offline ? 503 : 200)),
    );
    expect(find.text('Couldn’t load lyrics from LRCLIB.'), findsOneWidget);
    offline = false;
    await tap(t, find.text('Try again'));
    expect(find.text('No lyrics found.'), findsOneWidget);
    await tap(t, find.text('Add personal lyrics'));
    await t.enterText(find.byType(TextField), 'Own entry');
    await t.pumpAndSettle();
    await tap(t, find.text('Save'));
    expect(find.text('Own entry'), findsOneWidget);
    await tap(t, find.byTooltip('Text size'));
    await tap(t, find.text('Large'));
    await tap(t, find.text('Centre'));
    await tap(t, find.byType(Switch));
    expect(prefs.getInt('lyricsSize'), 2);
    expect(prefs.getBool('lyricsCentre'), true);
    expect(prefs.getBool('lyricsAwake'), false);
  });
}
