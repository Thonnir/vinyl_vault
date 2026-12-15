import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/l10n/app_localizations.dart';
import 'package:vinyl_vault/main.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/services/storage_service.dart';
import 'package:vinyl_vault/widgets/album_card.dart';

void main() {
  for (final language in ['sk', 'en']) {
    for (final size in [
      const Size(320, 568),
      const Size(640, 320),
      const Size(1024, 768),
      const Size(360, 800),
    ]) {
      testWidgets('$language main screens at $size', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        if (size.width == 360) {
          tester.platformDispatcher.textScaleFactorTestValue = 1.6;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        }
        SharedPreferences.setMockInitialValues({'language': language});
        final prefs = await SharedPreferences.getInstance();
        await StorageService(prefs).save([
          for (var i = 0; i < 6; i++)
            Album(
              id: 'a$i',
              title: 'A long album title number $i',
              artist: 'A long artist name',
              status: AlbumStatus.owned,
            ),
        ]);
        await tester.pumpWidget(VinylVaultApp(prefs: prefs));
        await tester.pumpAndSettle();
        final strings = lookupAppLocalizations(Locale(language));
        Future<void> tap(Finder item) async {
          await tester.ensureVisible(item);
          await tester.pumpAndSettle();
          await tester.tap(item);
          await tester.pumpAndSettle();
        }

        Future<void> back() async {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }

        final cards = find.byType(AlbumCard);
        expect(cards, findsNWidgets(6));
        expect(
          tester.getTopLeft(cards.first).dy,
          tester.getTopLeft(cards.at(1)).dy,
        );
        await tap(cards.first);
        expect(find.text(strings.details), findsOneWidget);
        await tap(find.byTooltip(strings.editAlbum));
        await back();
        await back();
        await tap(find.byTooltip(strings.settings));
        expect(find.text(strings.language), findsOneWidget);
        await back();
        await tap(find.byTooltip(strings.wishlist));
        await tap(find.byTooltip(strings.addAlbum));
        await tester.showKeyboard(find.byType(TextField));
        tester.view.viewInsets = FakeViewPadding(
          bottom: size.height < 400 ? 200 : 270,
        );
        await tester.pumpAndSettle();
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        await tap(find.text(strings.addManually));
        expect(find.text(strings.newAlbum), findsOneWidget);
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.first, 'New album');
        await tester.enterText(fields.at(1), 'Band');
        await tester.pumpAndSettle();
        await tap(find.text(strings.save));
        expect(find.text(strings.details), findsOneWidget);
        expect(StorageService(prefs).load()!.last.status, AlbumStatus.wanted);
        await back();
        expect(find.text('New album'), findsOneWidget);
      });
    }
  }
}
