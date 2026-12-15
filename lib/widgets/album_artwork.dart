import 'dart:io';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/collection_provider.dart';

class AlbumArtwork extends StatelessWidget {
  final String title;
  final String? url;
  final String? albumId;
  const AlbumArtwork({super.key, required this.title, this.url, this.albumId});

  static const colours = [
    Color(0xff84acba),
    Color(0xffce8065),
    Color(0xffd7b986),
    Color(0xff7fa997),
    Color(0xffa195bd),
    Color(0xffd6c6ab),
  ];

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      //use the bundled sleeve unless the user picked a custom cover
      if (albumId?.startsWith('demo-') == true) {
        return cover(AssetImage('assets/images/albums/$albumId.jpg'));
      }
      return placeholder();
    }
    final local = context.read<CollectionProvider>().coverFor(url!);
    if (url!.startsWith('https://')) {
      final preview = NetworkImage(url!);
      //keep the visible search cover while saving its offline copy
      if (local == null || imageCache.containsKey(preview)) {
        return cover(preview);
      }
    }
    if (local == null) return placeholder();

    return FutureBuilder<File?>(
      future: local,
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) return placeholder();
        return cover(FileImage(file));
      },
    );
  }

  Widget cover(ImageProvider image) {
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image(
          image: image,
          fit: BoxFit.cover,
          frameBuilder: (_, child, frame, _) =>
              frame == null ? placeholder() : child,
          errorBuilder: (_, _, _) => placeholder(),
        ),
      ),
    );
  }

  Widget placeholder() {
    //give each missing cover a consistent colour
    final index = title.codeUnits.fold(0, (sum, n) => sum + n) % colours.length;
    final colour = colours[index];
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colour, Color.lerp(colour, Colors.black, .42)!],
          ),
        ),
        child: FractionallySizedBox(
          widthFactor: .76,
          heightFactor: .76,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  Color(0xff161616),
                  Color(0xff44413f),
                  Color(0xff111111),
                  Color(0xff161616),
                  Color(0xff44413f),
                  Color(0xff111111),
                  Color(0xff161616),
                ],
              ),
            ),
            child: FractionallySizedBox(
              widthFactor: .34,
              heightFactor: .34,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colour,
                ),
                child: const Center(
                  child: CircleAvatar(
                    radius: 3,
                    backgroundColor: Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
