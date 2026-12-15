import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/main.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/collection_view.dart';
import 'package:vinyl_vault/services/storage_service.dart';

void main() {
  late SharedPreferences prefs;
  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    storage = StorageService(prefs);
    await storage.saveSort(AlbumSort.year);
    await storage.save([
      Album(
        id: '1',
        title: 'Želanie',
        artist: 'Band',
        notes: 'Darček',
        status: AlbumStatus.owned,
      ),
      Album(id: '2', title: 'Moon', artist: 'Band', status: AlbumStatus.wanted),
    ]);
  });

  Future<void> tap(WidgetTester tester, Finder button) async {
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('language changes immediately and survives restart', (
    tester,
  ) async {
    await tester.pumpWidget(VinylVaultApp(prefs: prefs));
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Nastavenia'));
    await tap(tester, find.text('English'));
    expect(find.text('Settings'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Sort and filter'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(VinylVaultApp(prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.text('Želanie'), findsOneWidget);
    expect(storage.load()!.first.notes, 'Darček');
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('Slovenčina'));
    expect(find.text('Nastavenia'), findsOneWidget);
  });

  testWidgets(
    'clear and restore require confirmation and preserve preferences',
    (tester) async {
      await prefs.setString('language', 'en');
      //serve the real demo file inside the widget test
      final data = File('assets/data/demo_collection.json').readAsBytesSync();
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        (_) async => data.buffer.asByteData(),
      );
      final demo = await storage.demoAlbums();
      await tester.pumpWidget(VinylVaultApp(prefs: prefs));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Settings'));
      for (final title in [
        'Restore demo collection',
        'Clear collection and wishlist',
      ]) {
        await tap(tester, find.text(title));
        await tap(tester, find.text('Cancel'));
        expect(storage.load(), hasLength(2));
      }
      await tap(tester, find.text('Clear collection and wishlist'));
      await tap(tester, find.text('Clear'));
      await storage.seedDemo();
      expect(storage.load(), isEmpty);
      expect(find.text('Your collection is empty.'), findsOneWidget);
      await tap(tester, find.byTooltip('Settings'));
      await tap(tester, find.text('Restore demo collection'));
      await tap(tester, find.text('Restore'));
      expect(storage.load()!.map((a) => a.id), demo.map((a) => a.id));
      expect(storage.sortOrder, AlbumSort.year);
      expect(find.byTooltip('Settings'), findsOneWidget);
    },
  );
}
