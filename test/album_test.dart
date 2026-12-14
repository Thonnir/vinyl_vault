import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/models/track.dart';

void main() {
  final album = Album(id: 'release-1', title: 'Noc, deň', artist: 'Štúdio');

  test('missing year and record count stay unknown', () {
    final result = Album.fromJson({
      'id': '1',
      'title': 'Demo',
      'artist': 'Band',
    });
    expect(result.releaseYear, isNull);
    expect(result.vinylCount, isNull);
    expect(result.tracks, isEmpty);
    expect(result.status, isNull);
  });

  test('six records keep all twelve sides and personal data after saving', () {
    final tracks = <Track>[];
    for (var i = 0; i < 12; i++) {
      final side = 'ABCDEFGHIJKL'[i];
      tracks.add(
        Track(
          title: 'Track $side',
          discNumber: i ~/ 2 + 1,
          position: '${side}1',
          durationMs: 180000,
        ),
      );
    }
    final box = album.copyWith(
      vinylCount: 6,
      tracks: tracks,
      status: AlbumStatus.owned,
      releaseYear: 2025,
      dateAdded: DateTime.utc(2026, 12, 14),
      genre: 'Soundtrack',
      artworkPath: 'covers/1.jpg',
      artworkUrl: 'https://example.org/1.jpg',
      rating: 5,
      notes: 'Výborný zvuk',
      isFavourite: true,
    );
    final saved = Album.fromJson(
      jsonDecode(jsonEncode(box)) as Map<String, dynamic>,
    );
    expect(saved.toJson(), box.toJson());
    expect(saved.tracks.map((t) => t.side).join(), 'ABCDEFGHIJKL');
    expect(saved.tracks.last.discNumber, 6);
    expect(saved.tracks.last.position, 'L1');
    expect(saved.tracks.last.durationMs, 180000);
  });

  test('numbered tracks do not get a guessed side', () {
    final track = Track.fromJson({'title': 'First', 'position': 1});
    expect(track.position, '1');
    expect(track.side, isNull);
    expect(const Track(title: 'Intro').side, isNull);
  });

  test('moving to owned keeps wishlist notes and allows clearing a rating', () {
    final wanted = album.copyWith(status: AlbumStatus.wanted, notes: 'Gift');
    final owned = wanted.copyWith(status: AlbumStatus.owned, rating: 4);
    expect(owned.notes, 'Gift');
    expect(owned.id, wanted.id);
    expect(wanted.rating, isNull);
    expect(owned.copyWith(clearRating: true).rating, isNull);
    expect(owned.rating, 4);
    expect(() => wanted.copyWith(rating: 3), throwsArgumentError);
    expect(() => wanted.copyWith(isFavourite: true), throwsArgumentError);
  });

  test('rejects invalid counts and ratings', () {
    expect(() => album.copyWith(vinylCount: 0), throwsArgumentError);
    for (final rating in [0, 6]) {
      expect(
        () => album.copyWith(status: AlbumStatus.owned, rating: rating),
        throwsArgumentError,
      );
    }
  });
}
