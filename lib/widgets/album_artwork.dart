import 'package:flutter/material.dart';

class AlbumArtwork extends StatelessWidget {
  final String title;
  final String? url;
  const AlbumArtwork({super.key, required this.title, this.url});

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
    if (url == null) return placeholder();
    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          url!,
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
