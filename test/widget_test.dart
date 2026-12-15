import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/main.dart';

import 'package:vinyl_vault/services/storage_service.dart';
import 'package:vinyl_vault/widgets/album_card.dart';

void main() {
  testWidgets('opens the empty collection in Slovak', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      VinylVaultApp(prefs: await SharedPreferences.getInstance()),
    );
    expect(find.text('Vinyl Vault'), findsOneWidget);
    expect(find.text('Zbierka je zatiaľ prázdna.'), findsOneWidget);
  });
  testWidgets('shows restored collection size on startup', (tester) async {
    SharedPreferences.setMockInitialValues({
      'albums': '[{"id":"1","title":"Moon","artist":"Band","status":"owned"}]',
    });
    await tester.pumpWidget(
      VinylVaultApp(prefs: await SharedPreferences.getInstance()),
    );
    expect(find.text('Moon'), findsOneWidget);
    expect(find.text('Albumy'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    await tester.tap(find.text('Náhodný album'));
    await tester.pumpAndSettle();
    expect(find.text('Detail albumu'), findsOneWidget);
    expect(find.text('Moon'), findsOneWidget);
    await tester.tap(find.byTooltip('Späť'));
    await tester.pumpAndSettle();
    expect(find.text('Albumy'), findsOneWidget);
  });

  testWidgets('shows a lower bound when one record count is missing', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'albums':
          '[{"id":"1","title":"Moon","artist":"Band","status":"owned","vinylCount":2},'
          '{"id":"2","title":"Sun","artist":"Band","status":"owned"}]',
    });
    await tester.pumpWidget(
      VinylVaultApp(prefs: await SharedPreferences.getInstance()),
    );
    expect(find.text('2+'), findsOneWidget);
  });

  testWidgets('demo albums appear once and never replace an empty saved list', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    await tester.runAsync(storage.seedDemo);
    await tester.pumpWidget(VinylVaultApp(prefs: prefs));
    expect(find.byType(AlbumCard), findsNWidgets(6));
    expect(find.text('7'), findsOneWidget);
    final demo = storage.load()!;
    expect(demo.every((a) => a.tracks.isNotEmpty), isTrue);
    final moon = demo.firstWhere((a) => a.id == 'demo-moon');
    expect(moon.tracks.first.side, 'A');
    await storage.save([moon.copyWith(tracks: [], notes: 'Keep me')]);
    await tester.runAsync(storage.seedDemo);
    expect(storage.load()!.single.notes, 'Keep me');
    expect(storage.load()!.single.tracks, isNotEmpty);
    await storage.save([]);
    await tester.runAsync(storage.seedDemo);
    expect(storage.load(), isEmpty);
  });

  testWidgets(
    'phone grid searches titles and artists without changing totals',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.runAsync(StorageService(prefs).seedDemo);
      await tester.pumpWidget(VinylVaultApp(prefs: prefs));
      final cards = find.byType(AlbumCard);
      expect(
        tester.getTopLeft(cards.at(0)).dy,
        tester.getTopLeft(cards.at(1)).dy,
      );
      expect(
        tester.getTopLeft(cards.at(2)).dy,
        greaterThan(tester.getTopLeft(cards.at(0)).dy),
      );
      await tester.binding.setSurfaceSize(const Size(900, 600));
      await tester.pump();
      expect(
        tester.getTopLeft(cards.at(2)).dy,
        tester.getTopLeft(cards.first).dy,
      );
      await tester.enterText(find.byType(TextField), 'dire STRAITS');
      await tester.pump();
      expect(cards, findsNWidgets(3));
      expect(find.text('7'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'rumours');
      await tester.pump();
      expect(cards, findsOneWidget);
      await tester.enterText(find.byType(TextField), 'no results');
      await tester.pump();
      expect(find.text('Nenašli sa žiadne albumy.'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();
      expect(cards, findsNWidgets(6));
    },
  );
}
