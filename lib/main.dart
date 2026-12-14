import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/collection_provider.dart';
import 'screens/collection_screen.dart';
import 'services/music_api_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await StorageService(prefs).seedDemo();
  runApp(VinylVaultApp(prefs: prefs));
}

class VinylVaultApp extends StatelessWidget {
  final SharedPreferences prefs;
  const VinylVaultApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CollectionProvider(StorageService(prefs)),
        ),
        Provider(
          create: (_) => MusicApiService(http.Client()),
          dispose: (_, api) => api.close(),
        ),
      ],
      child: MaterialApp(
        title: 'Vinyl Vault',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const CollectionScreen(),
      ),
    );
  }
}
