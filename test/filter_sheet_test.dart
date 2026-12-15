import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/main.dart';
import 'package:vinyl_vault/services/storage_service.dart';
import 'package:vinyl_vault/widgets/album_card.dart';

void main() {
  testWidgets(
    'apply and clear filters on a phone, remember only sorting on restart',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.runAsync(StorageService(prefs).seedDemo);
      await tester.pumpWidget(VinylVaultApp(prefs: prefs));
      final cards = find.byType(AlbumCard);
      Future<void> tap(Finder item) async {
        await tester.ensureVisible(item);
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      await tap(find.byTooltip('Zoradiť a filtrovať'));
      await tap(find.text('Názov'));
      await tap(find.text('Iba obľúbené'));
      await tap(find.byType(DropdownButtonFormField<String>).first);
      await tap(find.text('Dire Straits').last);
      await tap(find.byType(DropdownButtonFormField<String>).last);
      await tap(find.text('Rock').last);
      await tap(find.text('Použiť'));
      expect(cards, findsOneWidget);
      expect(find.text('Communiqué'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      await tap(find.byTooltip('Vymazať filtre'));
      expect(cards, findsNWidgets(6));
      expect(
        tester.widget<AlbumCard>(cards.first).album.title,
        'Brothers in Arms',
      );
      await tap(find.byTooltip('Zoradiť a filtrovať'));
      await tap(find.text('Iba obľúbené'));
      await tap(find.text('Použiť'));
      expect(cards, findsNWidgets(2));
      await tester.pumpWidget(const SizedBox());
      await prefs.reload();
      await tester.pumpWidget(VinylVaultApp(prefs: prefs));
      expect(cards, findsNWidgets(6));
      expect(
        tester.widget<AlbumCard>(cards.first).album.title,
        'Brothers in Arms',
      );
    },
  );
}
