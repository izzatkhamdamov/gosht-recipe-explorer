import 'package:material_ui/material_ui.dart';

/// Shows a photo from the internet with:
///   - a soft placeholder while it is loading,
///   - a friendly icon if the image cannot be loaded (e.g. no internet).
/// This way a broken image never crashes or breaks the layout.
class FoodImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const FoodImage({super.key, required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final Color placeholderColor = Theme.of(context)
        .colorScheme
        .surfaceContainerHighest;
    final Color iconColor = Theme.of(context).colorScheme.onSurfaceVariant;

    // No URL at all -> show the fallback icon immediately.
    if (url.isEmpty) {
      return _buildFallback(placeholderColor, iconColor);
    }

    return Image.network(
      url,
      fit: fit,
      // Called repeatedly while the image downloads.
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child; // Finished loading -> show the real image.
        }
        return Container(color: placeholderColor);
      },
      // Called if the download fails.
      errorBuilder: (context, error, stackTrace) {
        return _buildFallback(placeholderColor, iconColor);
      },
    );
  }

  Widget _buildFallback(Color background, Color iconColor) {
    return Container(
      color: background,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant_rounded, color: iconColor, size: 36),
    );
  }
}
