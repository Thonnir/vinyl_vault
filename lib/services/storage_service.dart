import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/album.dart';
import '../models/collection_view.dart';
import '../models/track.dart';

class StorageService {
  final SharedPreferences prefs;
  static const _key = 'albums';

  StorageService(this.prefs);

  AlbumSort get sortOrder =>
      AlbumSort.values
          .where((sort) => sort.name == prefs.get('albumSort'))
          .firstOrNull ??
      AlbumSort.artist;

  Future<bool> saveSort(AlbumSort sort) =>
      prefs.setString('albumSort', sort.name);

  Future<List<Album>> demoAlbums() async {
    final data = await rootBundle.loadString(
      'assets/data/demo_collection.json',
    );
    final now = DateTime.now();
    return _decode(data).map((a) => a.copyWith(dateAdded: now)).toList();
  }

  Future<void> seedDemo() async {
    List<Album>? saved;
    try {
      saved = load();
    } catch (_) {
      //let the collection screen report unreadable data
      return;
    }
    //only fill old demo genres once so a cleared field stays empty
    const upgraded = 'demoGenresAdded';
    final addGenres = prefs.getBool(upgraded) != true;
    bool missingData(Album a) =>
        a.id.startsWith('demo-') &&
        (a.tracks.isEmpty || (addGenres && a.genre == null));
    if (saved != null && !saved.any(missingData)) {
      //upgrade older saves without replacing the user's tracklists
      if (saved.any(_needsIds)) await save(saved);
      if (addGenres) await prefs.setBool(upgraded, true);
      return;
    }
    final demo = await demoAlbums();
    if (saved == null) {
      await save(demo);
      await prefs.setBool(upgraded, true);
      return;
    }

    //fill in missing details without bringing back deleted demo albums
    final originals = {for (final album in demo) album.id: album};
    await save([
      for (final album in saved)
        if (missingData(album))
          album.copyWith(
            tracks: album.tracks.isEmpty ? originals[album.id]?.tracks : null,
            genre: addGenres
                ? album.genre ?? originals[album.id]?.genre
                : album.genre,
          )
        else
          album,
    ]);
    await prefs.setBool(upgraded, true);
  }

  List<Album>? load() {
    final data = prefs.getString(_key);
    //an empty list means the user removed all albums
    if (data == null) return null;
    return _decode(data);
  }

  List<Album> _decode(String data) {
    final items = jsonDecode(data) as List;
    return items
        .map((item) => Album.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  bool _needsIds(Album album) =>
      album.tracks.any((track) => track.id == null || track.id!.isEmpty);

  Album _withTrackIds(Album album) {
    if (!_needsIds(album)) return album;
    final random = Random.secure();
    return album.copyWith(
      tracks: album.tracks.map((track) {
        if (track.id?.isNotEmpty == true) return track;
        final bytes = List.generate(16, (_) => random.nextInt(256));
        return Track.fromJson({
          ...track.toJson(),
          'id': 'local-${base64Url.encode(bytes)}',
        });
      }).toList(),
    );
  }

  Future<List<Album>> save(List<Album> albums) async {
    final entries = albums.map(_withTrackIds).toList();
    final saved = await prefs.setString(_key, jsonEncode(entries));
    if (!saved) throw StateError('Could not save albums');
    return entries;
  }
}
