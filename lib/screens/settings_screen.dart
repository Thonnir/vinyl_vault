import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
import '../providers/collection_provider.dart';
import '../providers/language_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool saving = false;

  Future<void> save(
    Future<void> Function() action, {
    bool close = false,
  }) async {
    setState(() => saving = true);
    try {
      await action();
      if (mounted && close) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveError)));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> confirm({required bool restore}) async {
    final strings = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(restore ? strings.restoreDemo : strings.clearLists),
        content: Text(restore ? strings.restoreWarning : strings.clearWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(restore ? strings.restore : strings.clear),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final collection = context.read<CollectionProvider>();
    await save(
      restore ? collection.restoreDemo : collection.clearLists,
      close: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final enabled = !saving && !context.watch<CollectionProvider>().loadFailed;
    final strings = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(strings.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.language,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'sk', label: Text('Slovenčina')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {language.locale.languageCode},
            onSelectionChanged: saving
                ? null
                : (value) => save(() => language.change(value.single)),
          ),
          const Divider(height: 48),
          ListTile(
            enabled: enabled,
            leading: const Icon(Icons.restore),
            title: Text(strings.restoreDemo),
            onTap: () => confirm(restore: true),
          ),
          ListTile(
            enabled: enabled,
            leading: const Icon(Icons.delete_outline),
            textColor: Theme.of(context).colorScheme.error,
            title: Text(strings.clearLists),
            onTap: () => confirm(restore: false),
          ),
        ],
      ),
    );
  }
}
