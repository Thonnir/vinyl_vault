import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/l10n/app_localizations.dart';
import 'package:vinyl_vault/services/storage_service.dart';
import 'package:vinyl_vault/widgets/album_card.dart';

void main() {
  testWidgets('every demo album has a bundled cover', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService(await SharedPreferences.getInstance());
    final albums = await tester.runAsync(storage.demoAlbums);
    for (final album in albums!) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 180,
              child: AlbumCard(album: album, onTap: () {}),
            ),
          ),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      final asset = image.image as AssetImage;
      expect(asset.assetName, 'assets/images/albums/${album.id}.jpg');
      final bytes = await tester.runAsync(
        () => rootBundle.load(asset.assetName),
      );
      expect(bytes!.lengthInBytes, greaterThan(0));
    }
  });
}
