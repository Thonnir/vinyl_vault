import 'package:flutter_test/flutter_test.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/collection_view.dart';

void main() {
  final albums = [
    Album(id: 'a', title: 'Echo', artist: 'North', status: AlbumStatus.owned),
    Album(
      id: 'b',
      title: 'Blue',
      artist: 'north',
      releaseYear: 1999,
      genre: 'Jazz',
      rating: 5,
      dateAdded: DateTime(2024),
      status: AlbumStatus.owned,
      isFavourite: true,
    ),
    Album(
      id: 'c',
      title: 'Zen',
      artist: 'North',
      releaseYear: 1987,
      genre: 'Rock',
      rating: 3,
      dateAdded: DateTime(2025),
      status: AlbumStatus.owned,
    ),
    Album(
      id: 'd',
      title: 'Dust',
      artist: 'East',
      releaseYear: 1990,
      genre: 'Jazz',
      dateAdded: DateTime(2023),
      status: AlbumStatus.owned,
    ),
  ];

  test('sorts a copy by artist then year and puts missing values last', () {
    String ids(AlbumSort sort) =>
        CollectionView(sort: sort).apply(albums).map((a) => a.id).join();
    expect(ids(AlbumSort.artist), 'dcba');
    expect(ids(AlbumSort.title), 'bdac');
    expect(ids(AlbumSort.year), 'cdba');
    expect(ids(AlbumSort.added), 'cbda');
    expect(ids(AlbumSort.rating), 'bcda');
    expect(albums.first.id, 'a');
  });

  test('filters combine with search and ignore case', () {
    final view = CollectionView(
      artist: 'North',
      genre: 'jazz',
      favouritesOnly: true,
    );
    expect(view.apply(albums, query: ' BLU ').single.id, 'b');
    expect(view.apply(albums, query: 'north').single.id, 'b');
    expect(view.apply(albums, query: 'Dust'), isEmpty);
    view.genre = 'Rock';
    expect(view.apply(albums), isEmpty);
    view.favouritesOnly = false;
    expect(view.apply(albums).single.id, 'c');
  });
}
