import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/track.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'upgrading twice preserves edited albums and distinguishes repeated songs',
    () async {
      SharedPreferences.setMockInitialValues({
        'albums': jsonEncode([
          {
            'id': 'demo-moon',
            'title': 'Custom title',
            'artist': 'Band',
            'status': 'owned',
            'notes': 'First pressing',
            'rating': 4,
            'tracks': [
              {'title': 'Intro'},
              {'title': 'Intro'},
            ],
          },
          {
            'id': 'box',
            'title': 'Box',
            'artist': 'Various',
            'status': 'wanted',
            'tracks': [
              {
                'title': 'Intro',
                'id': 'existing',
                'artist': 'Guest',
                'recordingId': 'studio',
              },
            ],
          },
        ]),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);
      await storage.seedDemo();
      final first = storage.load()!;
      expect(first.first.tracks.every((t) => t.id != null), isTrue);
      expect(first.first.tracks.map((t) => t.id).toSet(), hasLength(2));
      await prefs.reload();
      await storage.seedDemo();
      final restored = storage.load()!;
      expect(restored, hasLength(2));
      expect(restored.first.toJson(), first.first.toJson());
      expect(restored.first.notes, 'First pressing');
      expect(restored.first.rating, 4);
      expect(restored.first.genre, 'Progressive rock');
      expect(restored.first.title, 'Custom title');
      expect(restored.last.status, AlbumStatus.wanted);
      expect(restored.last.tracks.single.id, 'existing');
      expect(restored.last.tracks.single.artist, 'Guest');
      expect(restored.last.tracks.single.recordingId, 'studio');
    },
  );

  test('a new local track keeps its id through a move and restart', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final collection = CollectionProvider(storage);
    await collection.add(
      Album(
        id: 'box',
        title: 'Box',
        artist: 'Band',
        tracks: const [Track(title: 'Intro')],
      ),
      AlbumStatus.wanted,
    );
    final id = collection.wanted.single.tracks.single.id;
    expect(id, isNotNull);
    await collection.moveToCollection('box');
    expect(CollectionProvider(storage).owned.single.tracks.single.id, id);
  });
}
