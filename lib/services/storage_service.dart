import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/album.dart';

class StorageService {
  final SharedPreferences prefs;
  static const _key = 'albums';

  StorageService(this.prefs);

  Future<void> seedDemo() async {
    //only add the demo on a fresh install
    if (prefs.containsKey(_key)) return;
    final data = await rootBundle.loadString(
      'assets/data/demo_collection.json',
    );
    final now = DateTime.now();
    await save(_decode(data).map((a) => a.copyWith(dateAdded: now)).toList());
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
