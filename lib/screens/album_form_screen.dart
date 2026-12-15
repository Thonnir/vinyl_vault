import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../l10n/localization.dart';
import '../models/album.dart';
import '../providers/collection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/album_artwork.dart';

class AlbumFormScreen extends StatefulWidget {
  final AlbumStatus destination;

  final Album? album;
  const AlbumFormScreen({
    super.key,
    this.destination = AlbumStatus.owned,
    this.album,
  });

  @override
  State<AlbumFormScreen> createState() => _AlbumFormScreenState();
}

class _AlbumFormScreenState extends State<AlbumFormScreen> {
  final form = GlobalKey<FormState>();
  late AlbumStatus destination = widget.destination;
  String title = '';
  String artist = '';
  String genre = '';
  int? year;
  int? count;
  bool saving = false;
  Uint8List? picked;
  bool removeCover = false;

  Future<void> pickCover() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
        requestFullMetadata: false,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (mounted) setState(() => picked = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.imageError)));
    }
  }

  Widget coverPicker(Album? album) {
    final path = removeCover ? album?.artworkUrl : album?.cover;
    return Row(
      children: [
        SizedBox.square(
          dimension: 96,
          child: picked == null
              ? AlbumArtwork(
                  albumId: album?.id,
                  title: album?.title ?? '',
                  url: path,
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    picked!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(context.l10n.pickCover),
                onPressed: saving ? null : pickCover,
              ),
              if (picked != null ||
                  (!removeCover && album?.artworkPath != null))
                TextButton(
                  onPressed: saving
                      ? null
                      : () => setState(() {
                          if (picked == null) removeCover = true;
                          picked = null;
                        }),
                  child: Text(
                    picked != null
                        ? context.l10n.cancelPick
                        : context.l10n.removeCover,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    form.currentState!.save();
    final collection = context.read<CollectionProvider>();
    final original = widget.album;
    setState(() => saving = true);
    String? imported;
    try {
      //copy the selected picture only after the form is valid
      if (picked != null) {
        imported = await collection.artwork!.importCover(picked!);
      }
      final album = Album(
        id: original?.id ?? 'manual-${DateTime.now().microsecondsSinceEpoch}',
        status: original?.status,
        tracks: original?.tracks ?? const [],
        dateAdded: original?.dateAdded,
        rating: original?.rating,
        notes: original?.notes ?? '',
        isFavourite: original?.isFavourite ?? false,
        artworkUrl: original?.artworkUrl,
        artworkPath: imported ?? (removeCover ? null : original?.artworkPath),
        title: title,
        artist: artist,
        releaseYear: year,
        vinylCount: count,
        genre: genre.isEmpty ? null : genre,
      );
      if (original == null) {
        await collection.add(album, destination);
      } else {
        await collection.update(album);
      }
      if (mounted) Navigator.pop(context, album.id);
    } catch (_) {
      if (imported != null && collection.coverFor(imported) == null) {
        await collection.artwork?.remove(imported);
      }
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.albumError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          album == null ? context.l10n.newAlbum : context.l10n.editAlbum,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: pagePadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    coverPicker(album),
                    TextFormField(
                      initialValue: album?.title,
                      decoration: InputDecoration(
                        labelText: context.l10n.titleField,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          v!.trim().isEmpty ? context.l10n.titleRequired : null,
                      onSaved: (v) => title = v!.trim(),
                    ),
                    TextFormField(
                      initialValue: album?.artist,
                      decoration: InputDecoration(
                        labelText: context.l10n.artistField,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => v!.trim().isEmpty
                          ? context.l10n.artistRequired
                          : null,
                      onSaved: (v) => artist = v!.trim(),
                    ),
                    TextFormField(
                      initialValue: album?.releaseYear?.toString(),
                      decoration: InputDecoration(labelText: context.l10n.year),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v!.trim().isEmpty) return null;
                        return RegExp(r'^[1-9][0-9]{3}$').hasMatch(v.trim())
                            ? null
                            : context.l10n.yearInvalid;
                      },
                      onSaved: (v) => year = int.tryParse(v!.trim()),
                    ),
                    TextFormField(
                      initialValue: album?.vinylCount?.toString(),
                      decoration: InputDecoration(
                        labelText: context.l10n.recordCount,
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v!.trim().isEmpty) return null;
                        final number = int.tryParse(v.trim(), radix: 10);
                        return number == null || number < 1
                            ? context.l10n.countInvalid
                            : null;
                      },
                      onSaved: (v) =>
                          count = int.tryParse(v!.trim(), radix: 10),
                    ),
                    TextFormField(
                      initialValue: album?.genre,
                      decoration: InputDecoration(
                        labelText: context.l10n.genre,
                      ),
                      onSaved: (v) => genre = v!.trim(),
                    ),
                    if (album == null)
                      DropdownButtonFormField<AlbumStatus>(
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: context.l10n.destination,
                        ),
                        initialValue: destination,
                        items: [
                          DropdownMenuItem(
                            value: AlbumStatus.owned,
                            child: Text(context.l10n.collection),
                          ),
                          DropdownMenuItem(
                            value: AlbumStatus.wanted,
                            child: Text(
                              context.l10n.wishlist,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        onChanged: (value) => destination = value!,
                      ),
                    FilledButton(
                      onPressed: saving ? null : save,
                      child: Text(context.l10n.save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
