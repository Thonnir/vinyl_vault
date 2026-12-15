import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/album.dart';
import '../models/track.dart';
import '../models/collection_view.dart';
import '../services/artwork_service.dart';
import '../services/backup_service.dart';
import '../services/storage_service.dart';

class CollectionProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Album> _albums = [];
  bool _firstLaunch = false;
  bool get isFirstLaunch => _firstLaunch;

  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;

  final ArtworkService? artwork;
  final _covers = <String, Future<File?>>{};

  Future<File?>? coverFor(String url) => _covers[url];

  CollectionProvider(this._storage, {this.artwork}) {
    try {
      final saved = _storage.load();
      _firstLaunch = saved == null;
      _albums = saved ?? [];
      _loadCovers();
    } catch (error) {
      _loadFailed = true;
    }
  }

  void _loadCovers() {
    final service = artwork;
    if (service == null) return;
    for (final album in _albums) {
      final url = album.cover;
      if (url == null || _covers.containsKey(url)) continue;
      final loading = service.load(url);
      _covers[url] = loading;
      loading.then((file) {
        //the hero needs the cached file on its first frame
        if (file != null && _covers[url] == loading) {
          _covers[url] = SynchronousFuture<File?>(file);
        }
      });
    }
  }

  AlbumSort get sortOrder => _storage.sortOrder;
  Future<bool> saveSort(AlbumSort sort) => _storage.saveSort(sort);

  Album? findById(String id) => _albums.where((a) => a.id == id).firstOrNull;

  List<Album> get owned =>
      List.unmodifiable(_albums.where((a) => a.status == AlbumStatus.owned));

  List<Album> get wanted =>
      List.unmodifiable(_albums.where((a) => a.status == AlbumStatus.wanted));
  List<Album> get favourites =>
      List.unmodifiable(_albums.where((a) => a.isFavourite));

  //wait for the previous save before handling another tap
  Future<void> _pending = Future.value();

  Future<T> _queue<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    //return errors to the caller but allow the next save to run
    _pending = result.then<void>((_) {}, onError: (Object error) {});
    return result;
  }

  Future<void> _save(List<Album> albums) async {
    if (_loadFailed) throw StateError('Cannot overwrite unreadable albums');
    _albums = await _storage.save(albums);
    _firstLaunch = false;
    _loadCovers();
    notifyListeners();

    //two editions can use the same cover
    final used = _albums.map((album) => album.cover).toSet();
    for (final url in _covers.keys.toList()) {
      if (used.contains(url)) continue;
      final file = await _covers.remove(url);
      if (file != null) await artwork!.remove(url);
    }
  }

  Future<Uint8List> exportBackup() =>
      _queue(() => CollectionBackup.export(_albums, artwork));

  Future<void> restoreBackup(CollectionBackup backup) => _queue(() async {
    if (_loadFailed) throw StateError('Unreadable collection');
    for (final entry in backup.covers.entries) {
      final current = await _covers[entry.key];
      if (current != null && await current.exists()) continue;
      await artwork!.storeCover(entry.key, entry.value);
      _covers.remove(entry.key);
    }
    await _save(backup.albums);
  });

  Future<void> clearLists() => _queue(() => _save([]));

  Future<void> restoreDemo() =>
      _queue(() async => _save(await _storage.demoAlbums()));

  Future<bool> add(Album album, AlbumStatus status) => _queue(() async {
    //multiple physical copies could get separate ids later
    if (findById(album.id) != null) return false;
    final entry = album.copyWith(status: status, dateAdded: DateTime.now());
    await _save([..._albums, entry]);
    return true;
  });

  Future<void> update(Album album) => _queue(() => _update(album));

  Future<void> _update(Album album) {
    final index = _albums.indexWhere((a) => a.id == album.id);
    if (index < 0 || album.status == null) {
      throw ArgumentError('Invalid saved album');
    }
    final changed = [..._albums];
    changed[index] = album;
    return _save(changed);
  }

  //read the current album after earlier saves finish
  Future<void> _edit(String id, Album Function(Album) change) => _queue(() {
    final album = _albums.firstWhere((a) => a.id == id);
    return _update(change(album));
  });

  Future<void> saveLyrics(
    String albumId,
    String trackId, {
    String? personal,
    int? match,
    bool instrumental = false,
  }) => _edit(albumId, (album) {
    final tracks = [...album.tracks];
    final track = tracks.singleWhere((t) => t.id == trackId);
    //keep the selected version underneath a personal entry
    tracks[tracks.indexOf(track)] = Track.fromJson({
      ...track.toJson(),
      if (match == null) 'personalLyrics': personal,
      if (match != null) ...{'lyricsId': match, 'instrumental': instrumental},
    });
    return album.copyWith(tracks: tracks);
  });

  Future<void> toggleFavourite(String id) =>
      _edit(id, (a) => a.copyWith(isFavourite: !a.isFavourite));

  Future<void> setRating(String id, int? rating) =>
      _edit(id, (a) => a.copyWith(rating: rating, clearRating: rating == null));

  Future<void> setNotes(String id, String notes) =>
      _edit(id, (a) => a.copyWith(notes: notes));

  Future<void> moveToCollection(String id) => _queue(() {
    final album = wanted.firstWhere((a) => a.id == id);
    return _update(
      album.copyWith(status: AlbumStatus.owned, dateAdded: DateTime.now()),
    );
  });

  Future<void> remove(String id) {
    return _queue(() => _save(_albums.where((a) => a.id != id).toList()));
  }
}
