import 'track.dart';

enum AlbumStatus { owned, wanted }

class Album {
  final String id;
  final String title;
  final String artist;
  final int? releaseYear;
  final int? vinylCount;
  final String? genre;
  final String? artworkUrl;
  final String? artworkPath;
  String? get cover => artworkPath ?? artworkUrl;
  final List<Track> tracks;

  //search results have no status until we save them
  final AlbumStatus? status;
  final DateTime? dateAdded;
  final int? rating;
  final String notes;
  final bool isFavourite;

  Album({
    required this.id,
    required this.title,
    required this.artist,
    this.releaseYear,
    this.vinylCount,
    this.genre,
    this.artworkUrl,
    this.artworkPath,
    List<Track> tracks = const [],
    this.status,
    this.dateAdded,
    this.rating,
    this.notes = '',
    this.isFavourite = false,
  }) : tracks = List.unmodifiable(tracks) {
    if (rating != null && (rating! < 1 || rating! > 5)) {
      throw ArgumentError('Rating must be between 1 and 5');
    }
    if (vinylCount != null && vinylCount! < 1) {
      throw ArgumentError('Record count must be positive');
    }
    if (status != AlbumStatus.owned && (rating != null || isFavourite)) {
      throw ArgumentError(
        'Only owned albums can be rated or marked as favourites',
      );
    }
  }

  factory Album.fromJson(Map<String, dynamic> json) {
    final tracks = json['tracks'] as List? ?? [];
    return Album(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      releaseYear: json['releaseYear'] as int?,
      vinylCount: json['vinylCount'] as int?,
      genre: json['genre'] as String?,
      artworkUrl: json['artworkUrl'] as String?,
      artworkPath: json['artworkPath'] as String?,
      tracks: tracks
          .map((track) => Track.fromJson(track as Map<String, dynamic>))
          .toList(),
      status: json['status'] == null
          ? null
          : AlbumStatus.values.byName(json['status'] as String),
      dateAdded: json['dateAdded'] == null
          ? null
          : DateTime.parse(json['dateAdded'] as String),
      rating: json['rating'] as int?,
      notes: json['notes'] as String? ?? '',
      isFavourite: json['isFavourite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'releaseYear': releaseYear,
      'vinylCount': vinylCount,
      'genre': genre,
      'artworkUrl': artworkUrl,
      'artworkPath': artworkPath,
      'tracks': tracks.map((track) => track.toJson()).toList(),
      'status': status?.name,
      'dateAdded': dateAdded?.toIso8601String(),
      'rating': rating,
      'notes': notes,
      'isFavourite': isFavourite,
    };
  }

  Album copyWith({
    String? title,
    String? artist,
    int? releaseYear,
    int? vinylCount,
    String? genre,
    String? artworkUrl,
    String? artworkPath,
    List<Track>? tracks,
    AlbumStatus? status,
    DateTime? dateAdded,
    int? rating,
    bool clearRating = false,
    String? notes,
    bool? isFavourite,
  }) {
    return Album(
      id: id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      releaseYear: releaseYear ?? this.releaseYear,
      vinylCount: vinylCount ?? this.vinylCount,
      genre: genre ?? this.genre,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      artworkPath: artworkPath ?? this.artworkPath,
      tracks: tracks ?? this.tracks,
      status: status ?? this.status,
      dateAdded: dateAdded ?? this.dateAdded,
      rating: clearRating ? null : rating ?? this.rating,
      notes: notes ?? this.notes,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }
}
