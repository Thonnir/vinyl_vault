import 'dart:convert';
import 'dart:typed_data';

import '../models/album.dart';
import 'artwork_service.dart';

class CollectionBackup {
  final List<Album> albums;
  final Map<String, Uint8List> covers;

  CollectionBackup(this.albums, this.covers);

  static Future<Uint8List> export(
    List<Album> albums,
    ArtworkService? artwork,
  ) async {
    final covers = <String, String>{};
    for (final album in albums) {
      final key = album.cover;
      if (key == null || covers.containsKey(key)) continue;
      final data = await artwork?.cachedBytes(key);
      if (data != null) {
        covers[key] = base64Encode(data);
      } else if (album.artworkPath != null) {
        throw StateError('Missing gallery image');
      }
    }
    return utf8.encode(
      jsonEncode({'version': 1, 'albums': albums, 'covers': covers}),
    );
  }

  static Future<CollectionBackup> read(
    Uint8List bytes,
    ArtworkService? artwork,
  ) async {
    final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    if (data['version'] != 1) throw const FormatException('Unknown version');
    final albums = <Album>[];
    final ids = <String>{};
    final keys = <String>{};
    final images = data['covers'] as Map<String, dynamic>;
    for (final item in data['albums'] as List) {
      final album = Album.fromJson(item);
      final url = album.artworkUrl;
      final path = album.artworkPath;
      if (album.status == null ||
          album.id.trim().isEmpty ||
          !ids.add(album.id) ||
          album.artist.trim().isEmpty ||
          album.title.trim().isEmpty ||
          (path != null &&
              (!path.startsWith('gallery-') || !images.containsKey(path))) ||
          (url != null &&
              !RegExp(
                r'^https://coverartarchive\.org/release/[a-zA-Z0-9-]+/front-500$',
              ).hasMatch(url))) {
        throw const FormatException('Invalid album');
      }
      if (album.cover != null) keys.add(album.cover!);
      albums.add(album);
    }
    final covers = <String, Uint8List>{};
    for (final entry in images.entries) {
      final image = base64Decode(entry.value as String);
      if (!keys.contains(entry.key) ||
          artwork == null ||
          !await artwork.validBackupCover(entry.key, image)) {
        throw const FormatException('Invalid cover');
      }
      covers[entry.key] = image;
    }
    return CollectionBackup(albums, covers);
  }
}
