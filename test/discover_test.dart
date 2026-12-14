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
        child: const MaterialApp(home: CollectionScreen()),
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
}
