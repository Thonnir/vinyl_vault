import 'package:flutter/material.dart';

import '../l10n/localization.dart';
class RatingStars extends StatelessWidget {
  final int? rating;
  final ValueChanged<int?> onChanged;

  const RatingStars({super.key, required this.rating, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colours = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (int i = 1; i <= 5; i++)
          IconButton(
            tooltip: context.l10n.starRating(i),
            iconSize: 30,
            color: colours.primary,
            icon: Icon(i <= (rating ?? 0) ? Icons.star : Icons.star_border),
            onPressed: () => onChanged(i),
          ),
        if (rating != null)
          IconButton(
            tooltip: context.l10n.clearRating,
            color: colours.onSurfaceVariant,
            icon: const Icon(Icons.clear),
            onPressed: () => onChanged(null),
          ),
      ],
    );
  }
}
