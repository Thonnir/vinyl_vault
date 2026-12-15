import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/album.dart';
import '../models/music_release.dart';
import '../models/track.dart';

class MusicBrainzBusy extends http.ClientException {
  MusicBrainzBusy(Uri uri) : super('MusicBrainz is busy', uri);
}

class MusicApiService {
  final _recent = <(String, int), List<MusicRelease>>{};
  final http.Client _client;
  MusicApiService(this._client);

  void close() => _client.close();

  //musicbrainz allows one request per second
  Future<void> _nextRequest = Future.value();

  Future<http.Response> _request(Uri uri) async {
    final turn = _nextRequest;
    _nextRequest = turn.then(
      (_) => Future<void>.delayed(const Duration(milliseconds: 1100)),
    );
    await turn;

    return _client
        .get(
          uri,
          headers: {
            'User-Agent':
                'VinylVault/1.0 (https://github.com/Thonnir/vinyl_vault)',
          },
        )
        .timeout(const Duration(seconds: 15));
  }

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, String> params,
  ) async {
    final uri = Uri.https('musicbrainz.org', '/ws/2/release/$path', {
      ...params,
      'fmt': 'json',
    });
    var response = await _request(uri);
    for (final delay in [1, 2, 4]) {
      if (response.statusCode != 503 && response.statusCode != 429) break;
      //wait at least as long as musicbrainz asks before trying again
      final header = response.headers['retry-after'];
      final seconds = header == null ? 0 : int.tryParse(header);
      if (seconds == null || seconds < 0 || seconds > 5) break;
      await Future<void>.delayed(
        Duration(seconds: seconds > delay ? seconds : delay),
      );
      response = await _request(uri);
    }
    if (response.statusCode == 503 || response.statusCode == 429) {
      throw MusicBrainzBusy(uri);
    }
    if (response.statusCode != 200) {
      throw http.ClientException(
        'MusicBrainz HTTP ${response.statusCode}',
        uri,
      );
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected an object');
    }
    return data;
  }

  Future<List<MusicRelease>> search(String input, {int offset = 0}) async {
    if (input.trim().isEmpty) return [];
    final key = (input.trim().toLowerCase(), offset);
    final cached = _recent[key];
    if (cached != null) return cached;
    final text = input.trim().replaceAll('\\', '\\\\').replaceAll('"', '\\"');
    //prefer the exact phrase but allow the last word to be unfinished
    final words = RegExp(
      r'[\p{L}\p{N}]+',
      unicode: true,
    ).allMatches(text.toLowerCase()).map((match) => match[0]!).toList();
    var query = 'artist:"$text"^2 OR release:"$text"^2';
    if (words.isNotEmpty) {
      final prefix = '${words.join(' AND ')}*';
      query += ' OR artist:($prefix) OR release:($prefix)';
    }
    final data = await _get('', {
      'query': '($query) AND format:*vinyl*',
      'limit': '100',
      if (offset > 0) 'offset': offset.toString(),
    });
    final results = <MusicRelease>[];
    final releases = data['releases'];
    if (releases is! List) throw const FormatException('Missing releases');
    for (final item in releases.whereType<Map<String, dynamic>>()) {
      final album = _album(item);
      if (album == null) continue;
      final labels = item['label-info'] as List? ?? [];
      results.add(
        MusicRelease(
          album: album,
          groupId: item['release-group']?['id'] ?? album.id,
          country: item['country'],
          edition: item['disambiguation'],
          catalogueNumber: labels.isEmpty
              ? null
              : labels.first['catalog-number'],
        ),
      );
    }
    //only keep successful searches while the app is open
    if (results.isNotEmpty) {
      if (_recent.length >= 10) _recent.remove(_recent.keys.first);
      _recent[key] = List.unmodifiable(results);
    }
    return results;
  }

  Future<Album> lookup(String id) async {
    final item = await _get(id, {'inc': 'recordings artist-credits genres'});
    final album = _album(item);
    if (album == null || album.id != id) {
      throw const FormatException('Invalid vinyl release');
    }
    return album;
  }

  String? _artist(List? credits) {
    if (credits == null) return null;
    final artist = credits
        .map(
          (c) =>
              "${c['name'] ?? c['artist']?['name'] ?? ''}${c['joinphrase'] ?? ''}",
        )
        .join()
        .trim();
    return artist.isEmpty ? null : artist;
  }

  Album? _album(Map<String, dynamic> item) {
    final id = item['id'];
    final title = item['title'];
    final media = (item['media'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .where(
          (m) => (m['format'] ?? '').toString().toLowerCase().contains('vinyl'),
        )
        .toList();
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.isEmpty ||
        media.isEmpty) {
      return null;
    }
    final artist = _artist(item['artist-credit']);
    final year = int.tryParse((item['date'] ?? '').toString().split('-').first);
    final tracks = <Track>[];
    //count physical records only, even when the box includes a bonus cd
    for (int i = 0; i < media.length; i++) {
      final songs = media[i]['tracks'] as List? ?? [];
      for (final song in songs) {
        final recording = song['recording'];
        final name = song['title'] ?? recording?['title'];
        if (name is! String || name.isEmpty) continue;
        tracks.add(
          Track(
            id: song['id'],
            recordingId: recording?['id'],
            artist:
                _artist(song['artist-credit']) ??
                _artist(recording?['artist-credit']),
            title: name,
            discNumber: i + 1,
            position: song['number']?.toString(),
            durationMs: song['length'] ?? recording?['length'],
          ),
        );
      }
    }
    final genres = item['genres'] as List? ?? [];
    return Album(
      id: id,
      title: title,
      artist: artist ?? '—',
      releaseYear: year,
      vinylCount: media.length,
      tracks: tracks,
      genre: genres.isEmpty ? null : genres.first['name'],
      artworkUrl: item['cover-art-archive']?['front'] == true
          ? 'https://coverartarchive.org/release/$id/front-500'
          : null,
    );
  }
}
