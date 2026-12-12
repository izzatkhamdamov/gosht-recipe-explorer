import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/meal.dart';
import 'food_image.dart';

/// A rounded recipe card: photo on top, meal name below.
///
/// Used by the Meal list, Search, and Favorites screens.
/// If [onRemove] is given, a heart button is shown on the photo
/// so the meal can be removed from favorites.
class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    this.onRemove,
  });

  /// The settings for a responsive grid of meal cards.
  /// maxCrossAxisExtent = the maximum width of one card, so phones show
  /// 2 columns and tablets automatically show more.
  static const SliverGridDelegate gridDelegate =
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        childAspectRatio: 0.76,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      );

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    // Example: "Beef · British". Empty for short meal data.
    final String subtitle = [
      meal.category,
      meal.area,
    ].where((String text) => text.isNotEmpty).join(' · ');

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.cardShadow(context),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---- Photo (+ optional remove button) ----
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FoodImage(url: meal.smallImageUrl),
                    if (onRemove != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: _RemoveFavoriteButton(onPressed: onRemove!),
                      ),
                  ],
                ),
              ),

              // ---- Name and subtitle ----
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small white circle with a red heart, placed on top of the photo.
class _RemoveFavoriteButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _RemoveFavoriteButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        tooltip: 'Remove from favorites',
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: const Icon(Icons.favorite_rounded, color: Color(0xFFE53935)),
      ),
    );
  }
}
