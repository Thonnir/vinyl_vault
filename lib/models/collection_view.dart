import 'album.dart';

enum AlbumSort { artist, title, year, added, rating }

class CollectionView {
  AlbumSort sort;
  String? artist;
  String? genre;
  bool favouritesOnly;

  CollectionView({
    this.sort = AlbumSort.artist,
    this.artist,
    this.genre,
    this.favouritesOnly = false,
  });

  bool get filtered => artist != null || genre != null || favouritesOnly;

  List<Album> apply(List<Album> albums, {String query = ''}) {
    final text = query.trim().toLowerCase();
    final matches = albums.where((album) {
      final name = album.artist.trim().toLowerCase();
      if (favouritesOnly && !album.isFavourite) return false;
      if (artist != null && name != artist!.trim().toLowerCase()) return false;
      if (genre != null &&
          album.genre?.trim().toLowerCase() != genre!.trim().toLowerCase()) {
        return false;
      }
      return name.contains(text) || album.title.toLowerCase().contains(text);
    });
    //sort a copy so the order in storage stays the same
    return matches.toList()..sort(_compare);
  }

  int _compare(Album a, Album b) {
    final artist = a.artist.trim().toLowerCase().compareTo(
      b.artist.trim().toLowerCase(),
    );
    final title = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    final year = (a.releaseYear ?? 10000).compareTo(b.releaseYear ?? 10000);
    final order = switch (sort) {
      AlbumSort.artist => artist,
      AlbumSort.title => title,
      AlbumSort.year => year,
      AlbumSort.added => (b.dateAdded?.millisecondsSinceEpoch ?? -1).compareTo(
        a.dateAdded?.millisecondsSinceEpoch ?? -1,
      ),
      AlbumSort.rating => (b.rating ?? 0).compareTo(a.rating ?? 0),
    };
    if (order != 0) return order;
    if (artist != 0) return artist;
    if (year != 0) return year;
    if (title != 0) return title;
    return a.id.compareTo(b.id);
  }
}
