import 'package:vinyl_vault/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/models/album.dart';
import 'package:vinyl_vault/providers/collection_provider.dart';
import 'package:vinyl_vault/screens/album_detail_screen.dart';
import 'package:vinyl_vault/services/storage_service.dart';
import 'package:vinyl_vault/widgets/notes_dialog.dart';

void main() {
  testWidgets(
    'wishlist notes can be edited, cancelled and cleared without rating controls',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService(await SharedPreferences.getInstance());
      final collection = CollectionProvider(storage);
      await collection.add(
        Album(id: '1', title: 'Moon', artist: 'Band'),
        AlbumStatus.wanted,
      );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: collection,
          child: const MaterialApp(
            locale: Locale('sk'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: AlbumDetailScreen(albumId: '1'),
          ),
        ),
      );

      expect(find.byIcon(Icons.star_border), findsNothing);
      expect(find.byIcon(Icons.favorite_border), findsNothing);

      Future<void> edit(String text, String action) async {
        final button = find.text('Poznámky');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), text);
        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
      }

      await edit('Darček k narodeninám', 'Uložiť');
      expect(
        CollectionProvider(storage).wanted.single.notes,
        'Darček k narodeninám',
      );
      await edit('Nekupovať', 'Zrušiť');
      expect(find.text('Darček k narodeninám'), findsOneWidget);
      await edit('', 'Uložiť');
      expect(CollectionProvider(storage).wanted.single.notes, isEmpty);
    },
  );

  testWidgets('a failed save leaves the note available for retry', (
    tester,
  ) async {
    String? saved;
    bool storageUnavailable = true;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sk'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => NotesDialog(
                notes: 'Original',
                onSave: (value) async {
                  if (storageUnavailable) {
                    throw StateError('Storage unavailable');
                  }
                  saved = value;
                },
              ),
            ),
            child: const Text('Edit'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Original'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Draft');
    await tester.tap(find.text('Uložiť'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Poznámky sa nepodarilo uložiť.'), findsOneWidget);
    storageUnavailable = false;
    await tester.tap(find.text('Uložiť'));
    await tester.pumpAndSettle();
    expect(saved, 'Draft');
    expect(find.byType(NotesDialog), findsNothing);
  });
}
