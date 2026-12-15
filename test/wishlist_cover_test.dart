import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/l10n/app_localizations.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/screens/album_detail_screen.dart';
import 'package:vinyl_vault/services/artwork_service.dart';
import 'package:vinyl_vault/services/storage_service.dart';

class SlowArtwork extends ArtworkService {
  final download = Completer<File?>();
  SlowArtwork()
    : super(
        Directory.systemTemp,
        MockClient((_) async => fail('unexpected network request')),
      );

  @override
  Future<File?> load(String url) => download.future;
}

void main() {
  testWidgets('saving a preview to the wishlist keeps the displayed cover', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final artwork = SlowArtwork();
    final collection = CollectionProvider(
      StorageService(await SharedPreferences.getInstance()),
      artwork: artwork,
    );
    const url = 'https://coverartarchive.org/release/test/front-500';
    const preview = NetworkImage(url);
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(const Color(0xffcc8800), BlendMode.src);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(20, 20);
    picture.dispose();
    imageCache.putIfAbsent(
      preview,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image)),
      ),
    );
    addTearDown(() => imageCache.evict(preview));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: collection,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AlbumDetailScreen(
            albumId: '1',
            preview: Album(
              id: '1',
              title: 'Moon',
              artist: 'Band',
              artworkUrl: url,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RawImage), findsOneWidget);
    final button = find.text('Add to wishlist');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(collection.wanted.single.id, '1');
    expect(find.byType(CircleAvatar), findsNothing);
    expect(find.byType(RawImage), findsOneWidget);
    artwork.download.complete(null);
    await tester.pumpAndSettle();
    expect(find.byType(RawImage), findsOneWidget);
  });
}
