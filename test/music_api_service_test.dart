import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vinyl_vault/services/music_api_service.dart';

void main() {
  for (final (input, prefix) in [
    ('led zep', 'led AND zep*'),
    ('  Brothers  in Arm ', 'brothers AND in AND arm*'),
    ('Zepp', 'zepp*'),
    ('AC/DC', 'ac AND dc*'),
  ]) {
    test('search supports partial artist and album names for $input', () async {
      final api = MusicApiService(
        MockClient((request) async {
          final query = request.url.queryParameters['query']!;
          expect(query, contains('artist:($prefix)'));
          expect(query, contains('release:($prefix)'));
          expect(query, contains('AND format:*vinyl*'));
          return http.Response('{"releases":[]}', 200);
        }),
      );
      await api.search(input);
    });
  }

  test('search keeps vinyl editions and their release group', () async {
    var calls = 0;
    final api = MusicApiService(
      MockClient((request) async {
        calls++;
        expect(request.url.host, 'musicbrainz.org');
        expect(
          request.url.queryParameters['query'],
          contains('artist:"Björk"'),
        );
        expect(request.headers['User-Agent'], contains('VinylVault'));
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'releases': [
                for (final format in ['12" Vinyl', 'CD', 'Vinyl'])
                  {
                    'id': format,
                    'title': 'Debut',
                    'artist-credit': [
                      {'name': 'Björk'},
                    ],
                    'release-group': {'id': 'group'},
                    'country': 'GB',
                    'label-info': [
                      {'catalog-number': 'LP-1993'},
                    ],
                    'date': '1993-07-05',
                    'media': [
                      {'format': format},
                    ],
                  },
              ],
            }),
          ),
          200,
        );
      }),
    );
    expect(await api.search('  '), isEmpty);
    final results = await api.search(' Björk ');
    expect(results, hasLength(2));
    expect(await api.search('björk'), results);
    expect(calls, 1);
    expect(results.first.groupId, 'group');
    expect(results.first.country, 'GB');
    expect(results.first.catalogueNumber, 'LP-1993');
    expect(results.first.album.artist, 'Björk');
    expect(results.first.album.releaseYear, 1993);
    expect(results.first.album.vinylCount, 1);
    expect(results.first.album.status, isNull);
  });

  test(
    'lookup keeps all 63 positions across six LPs and skips bonus CDs',
    () async {
      final counts = [6, 6, 7, 6, 7, 6, 3, 7, 4, 4, 4, 3];
      final api = MusicApiService(
        MockClient((request) async {
          expect(request.url.path, '/ws/2/release/box');
          return http.Response(
            jsonEncode({
              'id': 'box',
              'title': 'Soundtrack',
              'artist-credit': [
                {'name': 'One', 'joinphrase': ' & '},
                {'name': 'Two'},
              ],
              'genres': [
                {'name': 'soundtrack'},
              ],
              'cover-art-archive': {'front': true},
              'media': [
                for (int i = 0; i < 12; i += 2)
                  {
                    'format': '12" Vinyl',
                    'tracks': [
                      for (int side = i; side < i + 2; side++)
                        for (int n = 1; n <= counts[side]; n++)
                          {
                            'id': 'track-$side-$n',
                            if (n == 1)
                              'artist-credit': [
                                {'name': 'Soloist', 'joinphrase': ' feat. '},
                                {
                                  'artist': {'name': 'Guest'},
                                },
                              ],
                            'number': '${"ABCDEFGHIJKL"[side]}$n',
                            'recording': {
                              'id': 'same-recording',
                              'title': 'Song',
                              'length': 170000,
                              'artist-credit': [
                                {'name': 'Orchestra'},
                              ],
                            },
                          },
                    ],
                  },
                {
                  'format': 'CD',
                  'tracks': [
                    {'title': 'Bonus'},
                  ],
                },
              ],
            }),
            200,
          );
        }),
      );
      final album = await api.lookup('box');
      expect(album.vinylCount, 6);
      expect(album.artist, 'One & Two');
      expect(album.releaseYear, isNull);
      expect(album.genre, 'soundtrack');
      expect(album.tracks, hasLength(63));
      expect(album.tracks.map((t) => t.id).toSet(), hasLength(63));
      expect(album.tracks.first.id, 'track-0-1');
      expect(album.tracks.first.recordingId, 'same-recording');
      expect(album.tracks.first.artist, 'Soloist feat. Guest');
      expect(album.tracks.last.artist, 'Orchestra');
      expect(album.tracks.last.discNumber, 6);
      expect(album.tracks.last.position, 'L3');
      expect(album.tracks.last.durationMs, 170000);
      expect(album.tracks.map((t) => t.side).toSet().length, 12);
    },
  );

  test('retry a busy server once and allow a real empty result', () async {
    var attempts = 0;
    final api = MusicApiService(
      MockClient((_) async {
        attempts++;
        if (attempts == 1) return http.Response('Busy', 503);
        return http.Response('{"releases":[]}', 200);
      }),
    );
    expect(await api.search('Unlisted'), isEmpty);
    expect(attempts, 2);
  });

  test('follow a short retry-after on the first search', () async {
    var attempts = 0;
    final api = MusicApiService(
      MockClient((_) async {
        attempts++;
        if (attempts <= 2) {
          return http.Response('Busy', 503, headers: {'retry-after': '1'});
        }
        return http.Response('{"releases":[]}', 200);
      }),
    );
    expect(await api.search('Band'), isEmpty);
    expect(attempts, 3);
  });

  test('leave long retry intervals to the user', () async {
    var attempts = 0;
    final api = MusicApiService(
      MockClient((_) async {
        attempts++;
        return http.Response('Busy', 503, headers: {'retry-after': '60'});
      }),
    );
    await expectLater(api.search('Band'), throwsA(isA<MusicBrainzBusy>()));
    expect(attempts, 1);
  });

  test('a persistent outage is not an empty search', () async {
    var attempts = 0;
    final api = MusicApiService(
      MockClient((_) async {
        attempts++;
        return http.Response('Busy', 503);
      }),
    );
    await expectLater(api.search('Band'), throwsA(isA<MusicBrainzBusy>()));
    expect(attempts, 4);
  });

  test('invalid response data produces a format error', () async {
    final api = MusicApiService(
      MockClient((_) async => http.Response('{}', 200)),
    );
    await expectLater(api.search('Band'), throwsFormatException);
  });
}
