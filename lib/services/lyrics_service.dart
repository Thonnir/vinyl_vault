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
      if (exact.isNotEmpty && automatic(exact, album, track) != null) {
        return exact;
      }
      if (exact.isNotEmpty) {
        final more = await find(query);
        return {
          for (final m in [...exact, ...more]) m.id: m,
        }.values.toList();
      }
    }
    return find(query);
  }

  LyricsMatch? automatic(List<LyricsMatch> matches, Album album, Track track) {
    //soundtrack compilations often have a different album name
    final title = _key(track.title);
    final artist = _key(track.artist ?? album.artist);
    final release = _key(album.title);
    final version = RegExp(
      r'\b(live|acoustic|remix|karaoke|demo|instrumental)\b',
      caseSensitive: false,
    );
    final original = version.firstMatch(album.title)?.group(0)?.toLowerCase();
    final ms = track.durationMs;
    LyricsMatch? best;
    var bestScore = -1;
    for (final m in matches) {
      if (_key(m.title) != title || _key(m.artist) != artist) continue;
      if (version.firstMatch(m.album)?.group(0)?.toLowerCase() != original) {
        continue;
      }
      final delta = ms != null && m.seconds != null
          ? (ms - m.seconds! * 1000).abs()
          : null;
      if (delta != null && delta > 2500) continue;
      final other = _key(m.album);
      var prefix = 0;
      while (prefix < release.length &&
          prefix < other.length &&
          release[prefix] == other[prefix]) {
        prefix++;
      }
      final score =
          (release == other ? 10000 : prefix.clamp(0, 50) * 100) +
          (delta == null ? 0 : 3000 - delta) +
          (m.instrumental ? 0 : 1);
      if (score > bestScore) {
        best = m;
        bestScore = score;
      }
    }
    return best;
  }
}
