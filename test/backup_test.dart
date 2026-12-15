import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/track.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/services/artwork_service.dart';
import 'package:vinyl_vault/services/backup_service.dart';
import 'package:vinyl_vault/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late ArtworkService artwork;
  late StorageService storage;
  late CollectionProvider collection;
  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  );
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService(await SharedPreferences.getInstance());
    folder = await Directory.systemTemp.createTemp('vault_backup');
    artwork = ArtworkService(
      folder,
      MockClient((_) async => fail('unexpected network request')),
    );
    collection = CollectionProvider(storage, artwork: artwork);
  });
  tearDown(() => folder.delete(recursive: true));

  test(
    'restore both lists, all twelve sides and both kinds of covers offline',
    () async {
      final path = await artwork.importCover(png);
      const url = 'https://coverartarchive.org/release/test/front-500';
      await artwork.storeCover(url, png);
      await collection.add(
        Album(
          id: '1',
          title: 'Expedition 33',
          artist: 'Test',
          vinylCount: 6,
          artworkPath: path,
          notes: 'Šesť platní',
          status: AlbumStatus.owned,
          rating: 5,
          isFavourite: true,
          tracks: List.generate(
            12,
            (i) => Track(
              title: 'Track $i',
              position: '${String.fromCharCode(65 + i)}1',
              discNumber: i ~/ 2 + 1,
            ),
          ),
        ),
        AlbumStatus.owned,
      );
      await collection.add(
        Album(id: '2', title: 'Moon', artist: 'Band', artworkUrl: url),
        AlbumStatus.wanted,
      );
      final original = jsonEncode(storage.load());
      final bytes = await collection.exportBackup();
      await collection.clearLists();
      expect(folder.listSync(), isEmpty);
      await collection.restoreBackup(
        await CollectionBackup.read(bytes, artwork),
      );
      expect(jsonEncode(storage.load()), original);
      expect(collection.owned.single.tracks.last.side, 'L');
      expect(collection.wanted.single.id, '2');
      for (final key in [url, path]) {
        expect(await (await collection.coverFor(key))!.readAsBytes(), png);
      }
    },
  );

  test(
    'reject incomplete, duplicate, corrupt and unsupported backups',
    () async {
      await collection.add(
        Album(id: '1', artist: 'A', title: 'B'),
        AlbumStatus.owned,
      );
      final item = collection.owned.single.toJson();
      final data = {
        'version': 1,
        'albums': [item],
        'covers': {},
      };
      for (final invalid in [
        {...data, 'version': 2},
        {
          ...data,
          'albums': [item, item],
        },
        {
          ...data,
          'albums': [
            {...item, 'status': null},
          ],
        },
        {
          ...data,
          'albums': [
            {...item, 'artworkPath': 'gallery-missing'},
          ],
        },
        {
          ...data,
          'covers': {'unused': 'broken'},
        },
      ]) {
        await expectLater(
          CollectionBackup.read(utf8.encode(jsonEncode(invalid)), artwork),
          throwsFormatException,
        );
      }
      expect(storage.load()!.single.id, '1');
    },
  );
}
