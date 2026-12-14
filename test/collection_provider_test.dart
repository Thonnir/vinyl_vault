import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/services/storage_service.dart';

void main() {
  final album = Album(id: '1', title: 'Moon', artist: 'Band');
  late CollectionProvider collection;

  Future<CollectionProvider> openCollection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return CollectionProvider(StorageService(prefs));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    collection = await openCollection();
  });

  test('saved albums return when reopening the collection', () async {
    await collection.add(album, AlbumStatus.owned);
    final restored = await openCollection();
    expect(restored.owned.single.title, 'Moon');
    expect(restored.owned.single.dateAdded, isNotNull);
  });
  test('a release cannot be added twice across lists', () async {
    await collection.add(album, AlbumStatus.wanted);
    expect(await collection.add(album, AlbumStatus.owned), isFalse);
    expect(collection.owned, isEmpty);
  });
  test('wishlist notes survive moving, rating and reopening', () async {
    await collection.add(album, AlbumStatus.wanted);
    await collection.update(collection.wanted.single.copyWith(notes: 'Gift'));
    await collection.moveToCollection(album.id);
    await collection.update(
      collection.owned.single.copyWith(rating: 5, isFavourite: true),
    );
    final restored = await openCollection();
    expect(restored.wanted, isEmpty);
    expect(restored.favourites.single.notes, 'Gift');
    expect(restored.owned.single.rating, 5);
  });
  test('removing the last album saves an empty collection', () async {
    await collection.add(album, AlbumStatus.owned);
    await collection.remove(album.id);
    final restored = await openCollection();
    expect(restored.owned, isEmpty);
    expect(restored.isFirstLaunch, isFalse);
  });
  test(
    'damaged saved data blocks writes instead of looking like a first launch',
    () async {
      SharedPreferences.setMockInitialValues({'albums': '{bad json'});
      final restored = await openCollection();
      expect(restored.loadFailed, isTrue);
      expect(restored.isFirstLaunch, isFalse);
      await expectLater(
        restored.add(album, AlbumStatus.owned),
        throwsStateError,
      );
    },
  );
  test(
    'quick additions keep both releases and reject a repeated tap',
    () async {
      final other = Album(id: '2', title: 'Moon', artist: 'Band');
      final results = await Future.wait([
        collection.add(album, AlbumStatus.owned),
        collection.add(other, AlbumStatus.owned),
        collection.add(album, AlbumStatus.wanted),
      ]);
      expect(results, [true, true, false]);
      expect((await openCollection()).owned, hasLength(2));
    },
  );

  test('quick personal edits keep all changes after reopening', () async {
    await collection.add(album, AlbumStatus.owned);
    await Future.wait([
      collection.toggleFavourite(album.id),
      collection.setRating(album.id, 4),
      collection.setNotes(album.id, 'Prvé vydanie'),
    ]);
    final restored = await openCollection();
    expect(restored.favourites.single.rating, 4);
    expect(restored.owned.single.notes, 'Prvé vydanie');
    await restored.setRating(album.id, null);
    await restored.toggleFavourite(album.id);
    final edited = (await openCollection()).owned.single;
    expect(edited.rating, isNull);
    expect(edited.isFavourite, isFalse);
    expect(edited.notes, 'Prvé vydanie');
  });
}
