import 'package:flutter/foundation.dart';

import '../models/album.dart';
import '../services/storage_service.dart';

class CollectionProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Album> _albums = [];
  bool _firstLaunch = false;
  bool get isFirstLaunch => _firstLaunch;

  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;

  CollectionProvider(this._storage) {
    try {
      final saved = _storage.load();
      _firstLaunch = saved == null;
      _albums = saved ?? [];
    } catch (error) {
      _loadFailed = true;
    }
  }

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
    await _storage.save(albums);
    _albums = albums;
    _firstLaunch = false;
    notifyListeners();
  }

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
