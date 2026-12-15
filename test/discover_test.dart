import 'package:vinyl_vault/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/music_release.dart';
import 'package:vinyl_vault/models/track.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/screens/collection_screen.dart';
import 'package:vinyl_vault/services/music_api_service.dart';
import 'package:vinyl_vault/services/storage_service.dart';

class TestCatalogue extends MusicApiService {
  TestCatalogue()
    : super(MockClient((_) => throw StateError('Unexpected request')));
  bool unavailable = false;
  int lookups = 0;

  @override
  Future<List<MusicRelease>> search(String input, {int offset = 0}) async {
    if (unavailable) throw Exception('Offline');
    if (input == 'Busy') throw MusicBrainzBusy(Uri.https('musicbrainz.org'));
    if (input != 'Sun') return [];
    return [
      for (final count in [1, 2])
        MusicRelease(
          groupId: 'sun',
          country: 'GB',
          album: Album(
            id: 'lp$count',
            title: 'Sun',
            artist: 'Band',
            releaseYear: 2000,
            vinylCount: count,
          ),
        ),
    ];
  }

  @override
  Future<Album> lookup(String id) async {
    lookups++;
    if (unavailable) throw Exception('Offline');
    return (await search('Sun'))
        .firstWhere((r) => r.album.id == id)
        .album
        .copyWith(
          tracks: [const Track(title: 'Light', position: 'A1')],
        );
  }
}

void main() {
  late TestCatalogue api;
  late StorageService storage;
  Future<void> start(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService(await SharedPreferences.getInstance());
    api = TestCatalogue();
    addTearDown(api.close);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CollectionProvider(storage)),
          Provider<MusicApiService>.value(value: api),
        ],
        child: const MaterialApp(
          locale: Locale('sk'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: CollectionScreen(),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Pridať album'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.widgetWithText(ListTile, text).evaluate().isEmpty
        ? find.text(text)
        : find.widgetWithText(ListTile, text);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'hold a search result and save the selected edition with tracks',
    (tester) async {
      await start(tester);
      await submit(tester, 'Sun');
      await tester.longPress(find.widgetWithText(ListTile, 'Sun'));
      await tester.pumpAndSettle();
      await tap(tester, '2000 · GB · 2 LP');
      await tap(tester, 'Pridať do zoznamu želaní');
      final saved = storage.load()!.single;
      expect(saved.status, AlbumStatus.wanted);
      expect(saved.id, 'lp2');
      expect(saved.tracks.single.title, 'Light');
    },
  );

  testWidgets(
    'choose an edition, preview, save and reopen without a duplicate lookup',
    (tester) async {
      await start(tester);
      await submit(tester, 'Sun');
      await tap(tester, 'Sun');
      await tap(tester, '2000 · GB · 2 LP');
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Poznámky'), findsNothing);
      await tap(tester, 'Pridať do zbierky');
      expect(storage.load()!.single.id, 'lp2');
      expect(storage.load()!.single.tracks.single.title, 'Light');
      expect(find.text('Pridať do zbierky'), findsNothing);
      await tester.tap(find.byTooltip('Späť'));
      await tester.pumpAndSettle();
      await tap(tester, 'Sun');
      await tap(tester, '2000 · GB · 2 LP');
      expect(api.lookups, 1);
      expect(find.text('Pridať do zbierky'), findsNothing);
    },
  );

  testWidgets(
    'empty search, no matches and network failures have separate states',
    (tester) async {
      await start(tester);
      await submit(tester, ' ');
      expect(
        find.text('Zadajte názov albumu alebo interpreta.'),
        findsOneWidget,
      );
      await submit(tester, 'Busy');
      expect(find.textContaining('MusicBrainz'), findsOneWidget);
      await submit(tester, 'Moon');
      expect(find.text('Nenašli sa žiadne vinylové vydania.'), findsOneWidget);
      api.unavailable = true;
      await submit(tester, 'Sun');
      api.unavailable = false;
      await tap(tester, 'Skúsiť znova');
      await tap(tester, 'Sun');
      api.unavailable = true;
      await tap(tester, '2000 · GB · 1 LP');
      expect(find.text('Vydanie sa nepodarilo načítať.'), findsOneWidget);
      api.unavailable = false;
      await tap(tester, 'Skúsiť znova');
      expect(find.text('Light'), findsOneWidget);
      expect(storage.load(), isNull);
    },
  );

  testWidgets(
    'a wanted release moves to the collection with its notes and tracks',
    (tester) async {
      await start(tester);
      await submit(tester, 'Sun');
      await tap(tester, 'Sun');
      await tap(tester, '2000 · GB · 2 LP');
      await tap(tester, 'Pridať do zoznamu želaní');
      expect(storage.load()!.single.status, AlbumStatus.wanted);
      await tap(tester, 'Poznámky');
      await tester.enterText(find.byType(TextField), 'Gift');
      await tap(tester, 'Uložiť');
      for (var i = 0; i < 2; i++) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      expect(find.text('Zbierka je zatiaľ prázdna.'), findsOneWidget);
      await tester.tap(find.byTooltip('Zoznam želaní'));
      await tester.pumpAndSettle();
      await tap(tester, 'Sun');
      await tap(tester, 'Presunúť do zbierky');
      final saved = storage.load()!.single;
      expect(saved.status, AlbumStatus.owned);
      expect(saved.notes, 'Gift');
      expect(saved.tracks.single.title, 'Light');
      expect(api.lookups, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Zoznam želaní je prázdny.'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Sun'), findsOneWidget);
    },
  );

  testWidgets('removing a wanted release requires confirmation', (
    tester,
  ) async {
    await start(tester);
    await submit(tester, 'Sun');
    await tap(tester, 'Sun');
    await tap(tester, '2000 · GB · 1 LP');
    await tap(tester, 'Pridať do zoznamu želaní');
    await tap(tester, 'Odobrať zo zoznamu želaní');
    await tap(tester, 'Zrušiť');
    expect(storage.load()!.single.id, 'lp1');
    await tap(tester, 'Odobrať zo zoznamu želaní');
    await tap(tester, 'Odobrať');
    expect(storage.load(), isEmpty);
    expect(find.text('Objavovať'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });
}
