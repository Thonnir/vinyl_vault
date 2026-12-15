import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../models/track.dart';

class TrackList extends StatefulWidget {
  final List<Track> tracks;

  final String albumArtist;

  const TrackList({super.key, required this.tracks, required this.albumArtist});

  @override
  State<TrackList> createState() => _TrackListState();
}

class _TrackListState extends State<TrackList> {
  int? selectedDisc;

  String duration(int ms) {
    final seconds = (ms / 1000).round();
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  Widget discButton(int number, bool selected) {
    final colours = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'LP $number',
      child: Semantics(
        selected: selected,
        child: TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
            backgroundColor: selected ? colours.primary : null,
            foregroundColor: selected
                ? colours.onPrimary
                : colours.onSurfaceVariant,
          ),
          onPressed: () => setState(() => selectedDisc = number),
          child: Text('$number'),
        ),
      ),
    );
  }

  Widget discSelector(List<int> discs, int disc) {
    final colours = Theme.of(context).colorScheme;
    return Material(
      color: colours.surface,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'LP',
                style: TextStyle(
                  color: colours.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  //scroll only when the numbers would be too small to tap
                  final minimum = max(
                    44.0,
                    MediaQuery.textScalerOf(context).scale(30),
                  );
                  final width = max(
                    minimum,
                    constraints.maxWidth / discs.length,
                  );
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final number in discs)
                          SizedBox(
                            width: width,
                            child: discButton(number, number == disc),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tracks.isEmpty) {
      return Text(context.l10n.noTracks);
    }

    final discs = widget.tracks.map((t) => t.discNumber).toSet();
    final disc = discs.contains(selectedDisc) ? selectedDisc : discs.first;
    final showDiscs = discs.length > 1 && !discs.contains(null);
    final tracks = widget.tracks
        .where((t) => !showDiscs || t.discNumber == disc)
        .toList();
    //keep the original order when side labels are missing
    final showSides = tracks.every((track) => track.side != null);

    final colours = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDiscs) discSelector(discs.whereType<int>().toList(), disc!),
        for (final (index, track) in tracks.indexed) ...[
          if (showSides && (index == 0 || tracks[index - 1].side != track.side))
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 4),
              child: Row(
                children: [
                  Text(
                    context.l10n.side(track.side!),
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: colours.primary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Divider()),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                if (track.position != null)
                  SizedBox(
                    width: 42,
                    child: Text(
                      track.position!,
                      style: TextStyle(color: colours.primary),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (track.artist != null &&
                          track.artist != widget.albumArtist)
                        Text(
                          track.artist!,
                          style: TextStyle(color: colours.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                if (track.durationMs != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      duration(track.durationMs!),
                      style: TextStyle(color: colours.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
