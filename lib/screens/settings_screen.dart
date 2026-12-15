import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
import '../models/album.dart';
import '../services/backup_service.dart';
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
    String? error,
  }) async {
    setState(() => saving = true);
    try {
      await action();
      if (mounted && close) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error ?? context.l10n.saveError)));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> exportBackup() async {
    final collection = context.read<CollectionProvider>();
    await save(() async {
      final bytes = await collection.exportBackup();
      if (!mounted) return;
      final date = DateTime.now().toIso8601String().split('T').first;
      final result = await FilePicker.saveFile(
        fileName: 'vinyl-vault-$date.json',
        bytes: bytes,
        mimeType: 'application/json',
      );
      if (!mounted || result == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.backupSaved)));
    }, error: context.l10n.backupError);
  }

  Future<void> importBackup() async {
    final collection = context.read<CollectionProvider>();
    final strings = context.l10n;
    CollectionBackup? selected;
    await save(() async {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (file == null) return;
      selected = await CollectionBackup.read(
        await file.readAsBytes(),
        collection.artwork,
      );
    }, error: strings.invalidBackup);
    final backup = selected;
    if (!mounted || backup == null) return;
    final owned = backup.albums
        .where((a) => a.status == AlbumStatus.owned)
        .length;
    final confirmed = await ask(
      strings.importBackup,
      strings.replaceLists(owned, backup.albums.length - owned),
      strings.restore,
    );
    if (!mounted || !confirmed) return;
    await save(() => collection.restoreBackup(backup), close: true);
  }

  Future<bool> ask(String title, String warning, String button) async {
    final strings = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(warning),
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
            child: Text(button),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> confirm({required bool restore}) async {
    final strings = context.l10n;
    final confirmed = await ask(
      restore ? strings.restoreDemo : strings.clearLists,
      restore ? strings.restoreWarning : strings.clearWarning,
      restore ? strings.restore : strings.clear,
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
          const Divider(height: 32),
          Text(
            strings.backupInfo,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          ListTile(
            enabled: enabled,
            leading: const Icon(Icons.file_upload_outlined),
            title: Text(strings.exportBackup),
            onTap: exportBackup,
          ),
          ListTile(
            enabled: enabled,
            leading: const Icon(Icons.file_download_outlined),
            title: Text(strings.importBackup),
            onTap: importBackup,
          ),
          if (saving) const LinearProgressIndicator(),
          const Divider(height: 32),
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
