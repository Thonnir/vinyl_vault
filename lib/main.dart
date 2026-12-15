import 'dart:io';

import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'providers/language_provider.dart';
import 'providers/collection_provider.dart';
import 'screens/collection_screen.dart';
import 'services/artwork_service.dart';
import 'services/music_api_service.dart';
import 'services/lyrics_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await StorageService(prefs).seedDemo();
  final directory = await getApplicationSupportDirectory();
  runApp(
    VinylVaultApp(
      prefs: prefs,
      covers: Directory('${directory.path}/album_covers'),
    ),
  );
}

class VinylVaultApp extends StatelessWidget {
  final SharedPreferences prefs;
  final Directory? covers;
  const VinylVaultApp({super.key, required this.prefs, this.covers});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: prefs),
        ChangeNotifierProvider(create: (_) => LanguageProvider(prefs)),
        Provider(
          create: (_) => http.Client(),
          dispose: (_, client) => client.close(),
        ),
        Provider(
          create: (context) => LyricsService(context.read<http.Client>()),
        ),
        ChangeNotifierProvider(
          create: (context) => CollectionProvider(
            StorageService(prefs),
            artwork: covers == null
                ? null
                : ArtworkService(covers!, context.read<http.Client>()),
          ),
        ),
        Provider(
          create: (_) => MusicApiService(http.Client()),
          dispose: (_, api) => api.close(),
        ),
      ],
      child: Consumer<LanguageProvider>(
        builder: (_, language, child) => MaterialApp(
          locale: language.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          title: 'Vinyl Vault',
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: const CollectionScreen(),
        ),
      ),
    );
  }
}
