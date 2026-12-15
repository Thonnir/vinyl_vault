import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/main.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/track.dart';
import 'package:vinyl_vault/services/storage_service.dart';
import 'package:vinyl_vault/widgets/album_artwork.dart';
import 'package:vinyl_vault/widgets/album_card.dart';

void main() {
  Future<void> openApp(WidgetTester tester, Album album) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await StorageService(prefs).save([
      Album(
        id: 'other',
        title: 'Moon',
        artist: 'Band',
        status: AlbumStatus.owned,
      ),
      album,
    ]);
    await tester.pumpWidget(VinylVaultApp(prefs: prefs));
  }

  Future<void> hold(WidgetTester tester) async {
    await tester.longPress(find.text('Sun'));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'hide search keyboard before wishlist opens and keep the query on return',
    (tester) async {
      await openApp(
        tester,
        Album(
          id: 'sun',
          title: 'Sun',
          artist: 'Trio',
          status: AlbumStatus.wanted,
        ),
      );
      final field = find.byType(TextField);
      await tester.enterText(field, 'moon');
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.tap(find.byTooltip('Zoznam želaní'));
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Sun'), findsOneWidget);
      expect(tester.testTextInput.hasAnyClients, isFalse);
      await choose(tester, find.byTooltip('Späť'));
      expect(tester.widget<TextField>(field).controller!.text, 'moon');
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(field);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
    },
  );

  testWidgets('dismiss quick actions from the cover or outside the panel', (
    tester,
  ) async {
    await openApp(
      tester,
      Album(id: 'sun', title: 'Sun', artist: 'Trio', status: AlbumStatus.owned),
    );
    for (final outside in [true, false]) {
      await hold(tester);
      final panel = find.byKey(const ValueKey('albumMenu'));
      final rect = tester.getRect(panel);
      expect(rect.width, lessThanOrEqualTo(312));
      await tester.tapAt(
        outside
            ? rect.topRight + const Offset(6, 30)
            : rect.topLeft + const Offset(42, 40),
      );
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      expect(find.byType(AlbumCard), findsNWidgets(2));
    }
  });

  testWidgets('long press to favourite, rate, clear and confirm removal', (
    tester,
  ) async {
    await openApp(
      tester,
      Album(id: 'sun', title: 'Sun', artist: 'Trio', status: AlbumStatus.owned),
    );
    final storage = StorageService(await SharedPreferences.getInstance());
    await hold(tester);
    await choose(tester, find.text('Pridať medzi obľúbené'));
    expect(storage.load()!.last.isFavourite, isTrue);
    await hold(tester);
    await choose(tester, find.text('Hodnotenie'));
    await choose(tester, find.byTooltip('4 z 5'));
    expect(storage.load()!.last.rating, 4);
    await hold(tester);
    await choose(tester, find.text('Hodnotenie'));
    await choose(tester, find.byTooltip('Zrušiť hodnotenie'));
    expect(storage.load()!.last.rating, isNull);
    for (final label in ['Zrušiť', 'Odobrať']) {
      await hold(tester);
      await choose(tester, find.text('Odobrať zo zbierky'));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(storage.load()!.length, 2);
      await choose(tester, find.text(label));
    }
    expect(storage.load()!.single.id, 'other');
  });

  testWidgets('move a wishlist album from its menu', (tester) async {
    await openApp(
      tester,
      Album(
        id: 'sun',
        title: 'Sun',
        artist: 'Trio',
        status: AlbumStatus.wanted,
      ),
    );
    await choose(tester, find.byTooltip('Zoznam želaní'));
    await hold(tester);
    expect(find.text('Hodnotenie'), findsNothing);
    await choose(tester, find.text('Presunúť do zbierky'));
    expect(
      StorageService(await SharedPreferences.getInstance()).load()!.last.status,
      AlbumStatus.owned,
    );
  });

  testWidgets('open a filtered album and return to the same results', (
    tester,
  ) async {
    await openApp(
      tester,
      Album(
        id: '2',
        title: 'Sun',
        artist: 'Trio',
        status: AlbumStatus.owned,
        releaseYear: 1985,
        vinylCount: 2,
        genre: 'Jazz',
      ),
    );
    await tester.enterText(find.byType(TextField), 'sun');
    await tester.pump();
    final card = find.byType(AlbumCard);
    final ink = tester.widget<InkWell>(
      find.descendant(of: card, matching: find.byType(InkWell)).first,
    );
    expect(ink.splashFactory, NoSplash.splashFactory);
    expect(ink.highlightColor, Colors.transparent);
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final flying = find.byElementPredicate(
      (e) =>
          e.widget is AlbumArtwork &&
          e.findAncestorWidgetOfExactType<Scaffold>() == null,
    );
    final size = tester.getSize(flying);
    expect(size.height, closeTo(size.width, .01));
    expect(find.byType(Hero, skipOffstage: false), findsAtLeastNWidgets(2));
    await tester.pumpAndSettle();
    expect(find.text('Detail albumu'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    expect(find.text('Trio · 1985 · 2 LP'), findsOneWidget);
    expect(find.text('Jazz'), findsOneWidget);
    await tester.tap(find.byTooltip('Späť'));
    await tester.pumpAndSettle();
    expect(find.text('sun'), findsOneWidget);
    expect(find.byType(AlbumCard), findsOneWidget);
  });

  for (final offset in [0.0, 80.0, 800.0]) {
    testWidgets('return from a tracklist scrolled by $offset', (tester) async {
      await openApp(
        tester,
        Album(
          id: 'long',
          title: 'Long album',
          artist: 'Band',
          status: AlbumStatus.owned,
          tracks: List.generate(40, (i) => Track(title: 'Song $i')),
        ),
      );
      await tester.tap(find.text('Long album'));
      await tester.pumpAndSettle();
      final scroll = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      if (offset == 0) {
        scroll.position.jumpTo(800);
        await tester.pumpAndSettle();
      }
      scroll.position.jumpTo(offset);
      await tester.pumpAndSettle();
      if (offset == 800) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tap(find.byTooltip('Späť'));
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      //a flying cover lives in the navigator overlay outside either page
      final flying = find.byElementPredicate(
        (e) =>
            e.widget is AlbumArtwork &&
            e.findAncestorWidgetOfExactType<Scaffold>() == null,
      );
      if (offset == 0) {
        final size = tester.getSize(flying);
        expect(size.height, closeTo(size.width, .01));
      }
      expect(flying, offset == 0 ? findsOneWidget : findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('Vinyl Vault'), findsOneWidget);
    });
  }

  testWidgets('a six record box opens the last side on a narrow phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await openApp(
      tester,
      Album(
        id: 'box',
        title: 'Box set',
        artist: 'Orchestra',
        vinylCount: 6,
        status: AlbumStatus.owned,
        tracks: [
          for (var i = 0; i < 12; i++)
            Track(
              title: 'Piece ${i + 1}',
              artist: i == 11 ? 'Guest soloist' : 'Orchestra',
              discNumber: i ~/ 2 + 1,
              position: '${"ABCDEFGHIJKL"[i]}1',
              durationMs: 182000,
            ),
        ],
      ),
    );
    await tester.tap(find.text('Box set'));
    await tester.pumpAndSettle();
    expect(find.text('Orchestra'), findsNothing);
    await tester.ensureVisible(find.byTooltip('LP 6'));
    await tester.tap(find.byTooltip('LP 6'));
    await tester.pumpAndSettle();
    expect(find.text('Strana K'), findsOneWidget);
    expect(find.text('Strana L'), findsOneWidget);
    expect(find.text('Piece 1'), findsNothing);
    expect(find.text('Guest soloist'), findsOneWidget);
    expect(find.text('Piece 12'), findsOneWidget);
    expect(find.text('Piece 11'), findsOneWidget);
    expect(find.text('3:02'), findsNWidgets(2));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Vinyl Vault'), findsOneWidget);
  });

  for (final complete in [true, false]) {
    testWidgets('one LP with complete side labels: $complete', (tester) async {
      await openApp(
        tester,
        Album(
          id: 'solo',
          title: 'Solo',
          artist: 'Band',
          status: AlbumStatus.owned,
          tracks: [
            const Track(title: 'First', discNumber: 1, position: 'A1'),
            Track(
              title: 'Second',
              discNumber: 1,
              position: complete ? 'B1' : '2',
            ),
          ],
        ),
      );
      await tester.tap(find.text('Solo'));
      await tester.pumpAndSettle();
      expect(find.text('LP'), findsNothing);
      expect(find.text('Strana A'), complete ? findsOneWidget : findsNothing);
      expect(find.text('Strana B'), complete ? findsOneWidget : findsNothing);
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
    });
  }

  testWidgets(
    'rate an album, clear the stars and see the favourite on the grid',
    (tester) async {
      await openApp(
        tester,
        Album(id: '2', title: 'Sun', artist: 'Trio', status: AlbumStatus.owned),
      );
      await tester.tap(find.text('Sun'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Pridať medzi obľúbené'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('4 z 5'));
      await tester.tap(find.byTooltip('4 z 5'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.star), findsNWidgets(4));
      await tester.tap(find.byTooltip('Zrušiť hodnotenie'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.star), findsNothing);
      await tester.tap(find.byTooltip('Späť'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    },
  );
}
