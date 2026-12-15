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
  String? selectedSide;

  String duration(int ms) {
    final seconds = (ms / 1000).round();
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tracks.isEmpty) {
      return Text(context.l10n.noTracks);
    }

    final discs = widget.tracks.map((t) => t.discNumber).toSet();
    final disc = selectedDisc ?? discs.first;
    final showDiscs = discs.length > 1 && !discs.contains(null);
    final tracks = widget.tracks.where(
      (t) => !showDiscs || t.discNumber == disc,
    );
    final sides = tracks.map((t) => t.side).toSet();
    //keep the full list if some tracks have no side label
    final showSides = !sides.contains(null);
    final side = selectedSide ?? sides.first;
    final visible = tracks.where((t) => !showSides || t.side == side);

    final colours = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDiscs)
          Wrap(
            spacing: 8,
            children: [
              for (final number in discs)
                ChoiceChip(
                  label: Text('LP $number'),
                  selected: number == disc,
                  showCheckmark: false,
                  selectedColor: colours.primary,
                  labelStyle: TextStyle(
                    color: number == disc
                        ? colours.onPrimary
                        : colours.onSurface,
                  ),
                  onSelected: (_) => setState(() {
                    selectedDisc = number;
                    selectedSide = null;
                  }),
                ),
            ],
          ),
        if (showSides)
          Wrap(
            spacing: 8,
            children: [
              for (final label in sides)
                TextButton(
                  onPressed: () => setState(() => selectedSide = label),
                  style: TextButton.styleFrom(
                    foregroundColor: side == label
                        ? colours.primary
                        : colours.onSurfaceVariant,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    backgroundColor: side == label ? colours.surface : null,
                  ),
                  child: Text(context.l10n.side(label!)),
                ),
            ],
          ),
        for (final track in visible)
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
    );
  }
}
