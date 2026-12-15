import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/main.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/track.dart';
import 'package:vinyl_vault/services/storage_service.dart';

void main() {
  late StorageService storage;
  Future<void> start(WidgetTester tester, [Album? album]) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    storage = StorageService(prefs);
    if (album != null) await storage.save([album]);
    await tester.pumpWidget(VinylVaultApp(prefs: prefs));
  }

  Future<void> tap(WidgetTester tester, Finder item) async {
    await tester.ensureVisible(item);
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, int index, String text) async {
    final field = find.byType(TextFormField).at(index);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
  }

  testWidgets('manual entry validates fields and saves an offline album', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await start(tester);
    await tap(tester, find.byTooltip('Pridať album'));
    await tap(tester, find.text('Pridať ručne'));
    await enter(tester, 2, '12');
    await enter(tester, 3, '0');
    await tap(tester, find.text('Uložiť'));
    expect(find.text('Zadajte názov albumu.'), findsOneWidget);
    expect(find.text('Zadajte interpreta.'), findsOneWidget);
    expect(find.text('Zadajte štvorciferný rok.'), findsOneWidget);
    expect(find.text('Zadajte kladné celé číslo.'), findsOneWidget);
    expect(storage.load(), isNull);
    await enter(tester, 0, '  Ráno  ');
    await enter(tester, 1, 'Band');
    await enter(tester, 2, '1980');
    await enter(tester, 3, '2');
    await enter(tester, 4, 'Rock');
    await tap(tester, find.text('Uložiť'));
    final saved = storage.load()!.single;
    expect(saved.title, 'Ráno');
    expect(saved.artist, 'Band');
    expect(saved.releaseYear, 1980);
    expect(saved.vinylCount, 2);
    expect(saved.genre, 'Rock');
    expect(saved.status, AlbumStatus.owned);
    expect(saved.dateAdded, isNotNull);
    expect(find.text('Detail albumu'), findsOneWidget);
  });

  testWidgets('editing keeps the release, tracks and personal details', (
    tester,
  ) async {
    final original = Album(
      id: 'release',
      title: 'Title',
      artist: 'Band',
      releaseYear: 2011,
      vinylCount: 2,
      genre: 'Jazz',
      rating: 5,
      isFavourite: true,
      notes: 'Gift',
      dateAdded: DateTime.utc(2025),
      status: AlbumStatus.owned,
      tracks: const [Track(id: 'track', title: 'Intro', position: 'A1')],
    );
    await start(tester, original);
    await tap(tester, find.text('Title'));
    await tap(tester, find.byTooltip('Upraviť album'));
    expect(find.text('2011'), findsOneWidget);
    await enter(tester, 0, 'New title');
    await enter(tester, 2, '');
    await enter(tester, 3, '');
    await enter(tester, 4, '');
    await tap(tester, find.text('Uložiť'));
    final saved = storage.load()!.single;
    expect(saved.title, 'New title');
    expect(saved.id, original.id);
    expect(saved.releaseYear, isNull);
    expect(saved.vinylCount, isNull);
    expect(saved.genre, isNull);
    expect(saved.isFavourite, isTrue);
    expect(saved.rating, 5);
    expect(saved.dateAdded, original.dateAdded);
    expect(saved.notes, 'Gift');
    expect(saved.tracks.single.id, 'track');
    expect(find.text('New title'), findsOneWidget);
  });

  testWidgets('a wishlist entry can be created with just a title and artist', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.byTooltip('Zoznam želaní'));
    await tap(tester, find.byTooltip('Pridať album'));
    await tap(tester, find.text('Pridať ručne'));
    await enter(tester, 0, 'Test');
    await enter(tester, 1, 'Artist');
    await tap(tester, find.text('Uložiť'));
    expect(storage.load()!.single.status, AlbumStatus.wanted);
    expect(storage.load()!.single.vinylCount, isNull);
    await tap(tester, find.byTooltip('Upraviť album'));
    await enter(tester, 0, 'Cancelled');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(storage.load()!.single.title, 'Test');
  });

  testWidgets('clearing a demo genre survives startup', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    storage = StorageService(prefs);
    await tester.runAsync(storage.seedDemo);
    await tester.pumpWidget(VinylVaultApp(prefs: prefs));
    await tap(tester, find.text('Communiqué'));
    await tap(tester, find.byTooltip('Upraviť album'));
    await enter(tester, 4, '');
    await tap(tester, find.text('Uložiť'));
    await tester.runAsync(storage.seedDemo);
    expect(
      storage.load()!.firstWhere((a) => a.title == 'Communiqué').genre,
      isNull,
    );
  });
}
