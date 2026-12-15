import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/album.dart';
import '../models/track.dart';

class LyricsMatch {
  final int id;
  final String artist, title, album, text;
  final int? seconds;
  final bool instrumental;

  LyricsMatch(Map<String, dynamic> data)
    : id = data['id'] as int,
      artist = data['artistName'] as String,
      title = data['trackName'] as String,
      album = data['albumName'] as String? ?? '',
      seconds = (data['duration'] as num?)?.round(),
      instrumental = data['instrumental'] == true,
      text =
          (data['plainLyrics'] as String? ??
                  (data['syncedLyrics'] as String? ?? '').replaceAll(
                    RegExp(r'\[\d+:\d+(?:\.\d+)?\][ \t]*'),
                    '',
                  ))
              .trim();

  Uri get source => Uri.https('lrclib.net', '/api/get/$id');
  bool get available => instrumental || text.isNotEmpty;
}

class LyricsService {
  final http.Client client;
  LyricsService(this.client);

  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    final response = await client
        .get(
          Uri.https('lrclib.net', '/api/$path', query),
          headers: {
            'User-Agent':
                'Vinyl Vault v1.3 (https://github.com/Thonnir/vinyl_vault)',
          },
        )
        .timeout(const Duration(seconds: 12));
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw http.ClientException('LRCLIB ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<LyricsMatch?> byId(int id) async {
    final data = await _get('get/$id');
    if (data == null) return null;
    final entry = LyricsMatch(data);
    return entry.available ? entry : null;
  }

  String _key(String s) =>
      s.toLowerCase().replaceAll(RegExp(r"[^\p{L}\p{N}]", unicode: true), '');

  Future<List<LyricsMatch>> search(
    Album album,
    Track track, {
    bool all = false,
  }) async {
    final artist = track.artist ?? album.artist;
    final query = {'track_name': track.title, 'artist_name': artist};
    final seconds = track.durationMs == null
        ? null
        : (track.durationMs! / 1000).round();
    if (!all && seconds != null && seconds >= 1 && seconds <= 3600) {
      final data = await _get('get', {
        ...query,
        'album_name': album.title,
        'duration': '$seconds',
      });
      if (data != null) {
        final entry = LyricsMatch(data);
        if (entry.available && automatic([entry], album, track) != null) {
          return [entry];
        }
      }
    }

    Future<List<LyricsMatch>> find(Map<String, String> params) async {
      final rows = await _get('search', params) as List? ?? [];
      final entries = rows
          .map((row) => LyricsMatch(row))
          .where((e) => e.available)
          .toList();
      if (seconds != null) {
        int distance(LyricsMatch m) =>
            m.seconds == null ? 99999 : (seconds - m.seconds!).abs();
        entries.sort((a, b) => distance(a).compareTo(distance(b)));
      }
      return entries;
    }

    if (!all) {
      final exact = await find({...query, 'album_name': album.title});
      if (exact.isNotEmpty) return exact;
    }
    return find(query);
  }

  LyricsMatch? automatic(List<LyricsMatch> matches, Album album, Track track) {
    //don't guess between live and studio recordings
    final ms = track.durationMs;
    final exact = matches.where(
      (m) =>
          _key(m.artist) == _key(track.artist ?? album.artist) &&
          _key(m.title) == _key(track.title) &&
          _key(m.album) == _key(album.title) &&
          (ms == null ||
              (m.seconds != null && (ms / 1000 - m.seconds!).abs() <= 2)),
    );
    return exact.length == 1 ? exact.single : null;
  }
}
