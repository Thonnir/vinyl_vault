import 'package:flutter/material.dart';

import 'screens/collection_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const VinylVaultApp());
}

class VinylVaultApp extends StatelessWidget {
  const VinylVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vinyl Vault',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const CollectionScreen(),
    );
  }
}
