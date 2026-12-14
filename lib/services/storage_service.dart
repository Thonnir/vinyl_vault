import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/album.dart';

class StorageService {
  final SharedPreferences prefs;
  static const _key = 'albums';

  StorageService(this.prefs);

  List<Album>? load() {
    final data = prefs.getString(_key);
    //an empty list means the user removed all albums
    if (data == null) return null;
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
