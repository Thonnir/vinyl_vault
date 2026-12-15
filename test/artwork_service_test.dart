import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vinyl_vault/widgets/album_artwork.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/services/storage_service.dart';
import 'package:vinyl_vault/services/artwork_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const url = 'https://coverartarchive.org/release/test/front-500';
  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  );
  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('vault_test');
  });

  tearDown(() => folder.delete(recursive: true));

  testWidgets(
    'a cached sleeve appears on the first frame of a new artwork widget',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService(await SharedPreferences.getInstance());
      await storage.save([
        Album(
          id: '1',
          artist: 'Band',
          title: 'Moon',
          status: AlbumStatus.owned,
          artworkUrl: url,
        ),
      ]);
      final client = MockClient((_) async => http.Response.bytes(png, 200));
      final collection = await tester.runAsync(() async {
        final provider = CollectionProvider(
          storage,
          artwork: ArtworkService(folder, client),
        );
        await provider.coverFor(url);
        return provider;
      });
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: collection!,
          child: const MaterialApp(home: SizedBox()),
        ),
      );
      final file = await tester.runAsync(() => collection.coverFor(url)!);
      final context = tester.element(find.byType(SizedBox).last);
      await tester.runAsync(() => precacheImage(FileImage(file!), context));
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: collection,
          child: const MaterialApp(
            home: AlbumArtwork(title: 'Moon', url: url),
          ),
        ),
      );
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.byType(CircleAvatar), findsNothing);
      client.close();
    },
  );

  test('a wide cover survives the small image check', () async {
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(const ui.Color(0xffcc8800), ui.BlendMode.src);
    final picture = recorder.endRecording();
    final image = await picture.toImage(500, 480);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    final service = ArtworkService(
      folder,
      MockClient((_) async => fail('offline')),
    );
    final name = await service.importCover(data!.buffer.asUint8List());
    expect(await service.load(name), isNotNull);
  });

  test('a fresh service can open saved artwork offline', () async {
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      return http.Response.bytes(png, 200);
    });
    final first = ArtworkService(folder, client);
    final file = await first.load(url);
    expect(await file!.readAsBytes(), png);
    final reopened = ArtworkService(folder, client);
    expect(await (await reopened.load(url))!.readAsBytes(), png);
    expect(requests, 1);
  });

  test('failed and invalid downloads can be retried and damaged files are repaired', () async {
    var attempts = 0;
    final service = ArtworkService(
      folder,
      MockClient((_) async {
        attempts++;
        if (attempts == 1) throw http.ClientException('Offline');
        if (attempts == 2) return http.Response('Error page', 200);
        return http.Response.bytes(png, 200);
      }),
    );
    expect(await service.load(url), isNull);
    expect(await service.load(url), isNull);
    final file = await service.load(url);
    await file!.writeAsString('damaged');
    expect(await (await service.load(url))!.readAsBytes(), png);
    expect(attempts, 4);
  });

  test('saved albums get covers on startup and only the last removal deletes a shared file', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final owned = Album(
      id: '1',
      title: 'Moon',
      artist: 'Band',
      artworkUrl: url,
      status: AlbumStatus.owned,
    );
    await storage.save([owned]);
    final service = ArtworkService(
      folder,
      MockClient((_) async => http.Response.bytes(png, 200)),
    );
    final collection = CollectionProvider(storage, artwork: service);
    final file = await collection.coverFor(url);
    expect(await file!.exists(), isTrue);
    final other = Album(id: '2', title: 'Sun', artist: 'Band', artworkUrl: url);
    await collection.add(other, AlbumStatus.wanted);
    await collection.remove('1');
    expect(await file.exists(), isTrue);
    await collection.moveToCollection('2');
    expect(collection.owned.single.artworkUrl, url);
    expect(await collection.coverFor(url), same(file));
    expect(await file.exists(), isTrue);
    await collection.remove('2');
    expect(await file.exists(), isFalse);
    await collection.add(other, AlbumStatus.owned);
    expect(await (await collection.coverFor(url))!.exists(), isTrue);
  });

  test(
    'gallery covers survive restart and removing a cover preserves the photo',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService(await SharedPreferences.getInstance());
      final photo = await File('${folder.path}/original.png').writeAsBytes(png);
      final artwork = ArtworkService(
        folder,
        MockClient((_) async => throw StateError('Offline')),
      );
      final collection = CollectionProvider(storage, artwork: artwork);
      final path = await artwork.importCover(await photo.readAsBytes());
      expect(path, isNot(contains('/')));
      final album = Album(
        id: '1',
        title: 'Intro',
        artist: 'Band',
        artworkPath: path,
      );
      await collection.add(album, AlbumStatus.wanted);
      final reopened = CollectionProvider(storage, artwork: artwork);
      final cover = await reopened.coverFor(
        reopened.wanted.single.artworkPath!,
      );
      expect(await cover!.readAsBytes(), png);
      await reopened.remove('1');
      expect(await cover.exists(), isFalse);
      expect(await photo.readAsBytes(), png);
    },
  );
}
