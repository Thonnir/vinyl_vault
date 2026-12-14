import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/album.dart';

class StorageService {
  final SharedPreferences prefs;
  static const _key = 'albums';

  StorageService(this.prefs);

  Future<void> seedDemo() async {
    List<Album>? saved;
    try {
      saved = load();
    } catch (_) {
      //let the collection screen report unreadable data
      return;
    }
    bool missingTracks(Album a) => a.id.startsWith('demo-') && a.tracks.isEmpty;
    if (saved != null && !saved.any(missingTracks)) return;
    final data = await rootBundle.loadString(
      'assets/data/demo_collection.json',
    );
    final demo = _decode(data);
    if (saved == null) {
      final now = DateTime.now();
      await save(demo.map((a) => a.copyWith(dateAdded: now)).toList());
      return;
    }

    //fill in missing tracks without bringing back deleted demo albums
    final tracks = {for (final album in demo) album.id: album.tracks};
    await save([
      for (final album in saved)
        if (missingTracks(album))
          album.copyWith(tracks: tracks[album.id])
        else
          album,
    ]);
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

  Future<void> save(List<Album> albums) async {
    final saved = await prefs.setString(_key, jsonEncode(albums));
    if (!saved) throw StateError('Could not save albums');
  }
}
