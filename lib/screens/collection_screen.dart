import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/collection_provider.dart';
import '../theme/app_theme.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final collection = context.watch<CollectionProvider>();
    final count = collection.owned.length;
    String message = 'Zbierka je zatiaľ prázdna.';
    if (collection.loadFailed) {
      message =
          'Zbierku sa nepodarilo načítať. Uložené údaje zostali nezmenené.';
    } else if (count > 0) {
      message = 'Počet albumov: $count';
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Vinyl Vault')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: pagePadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.album_outlined,
                  size: 72,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
