import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/food_image.dart';
import '../widgets/status_views.dart';

/// Shows the full recipe: photo, name, category, area, ingredients,
/// instructions, a favorite (heart) button and an optional YouTube button.
///
/// The [meal] passed in can be:
///   - SHORT data (from the meal list)  -> we download the full recipe
///     with lookup.php,
///   - FULL data (from search, random or favorites) -> we use it directly,
///     so no extra API request is needed.
class MealDetailScreen extends StatefulWidget {
  final Meal meal;

  const MealDetailScreen({super.key, required this.meal});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _favoritesStorage = FavoritesStorage();

  late Meal _meal; // The meal we are showing (replaced by the full version).
  bool _isLoading = false;
  String? _errorMessage;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _meal = widget.meal;
    _loadFavoriteStatus();

    // Only call the API if we do not have the full recipe yet.
    if (!_meal.hasFullDetails) {
      _loadFullDetails();
    }
  }

  /// Checks shared_preferences to see if this meal is already a favorite.
  Future<void> _loadFavoriteStatus() async {
    final bool isFavorite = await _favoritesStorage.isFavorite(_meal.id);
    if (!mounted) return;
    setState(() => _isFavorite = isFavorite);
  }

  /// Downloads the full recipe with lookup.php.
  Future<void> _loadFullDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Meal? fullMeal = await _api.fetchMealDetails(_meal.id);
      if (!mounted) return;

      setState(() {
        if (fullMeal == null) {
          _errorMessage = 'Sorry, this recipe could not be found.';
        } else {
          _meal = fullMeal;
        }
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error is MealApiException
            ? error.message
            : 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  /// Adds or removes this meal from the favorites.
  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await _favoritesStorage.removeFavorite(_meal.id);
    } else {
      await _favoritesStorage.addFavorite(_meal);
    }
    if (!mounted) return;

    setState(() => _isFavorite = !_isFavorite);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          _isFavorite ? 'Saved to favorites' : 'Removed from favorites',
        ),
      ),
    );
  }

  /// Opens the recipe video in the YouTube app or the browser.
  Future<void> _openVideo() async {
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(_meal.youtubeUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (error) {
      opened = false;
    }

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  /// Splits the instructions text into separate steps (one per line).
  List<String> _getInstructionSteps() {
    final List<String> steps = [];

    for (final String line in _meal.instructions.split('\n')) {
      String text = line.trim();

      // Skip empty lines and headings like "STEP 1" (we number steps ourselves).
      final bool isStepHeading = RegExp(
        r'^step\s*\d+[.:]?$',
        caseSensitive: false,
      ).hasMatch(text);
      if (text.isEmpty || isStepHeading) continue;

      // Remove numbers the recipe already has, e.g. "1. Preheat" -> "Preheat".
      text = text.replaceFirst(RegExp(r'^\d+[.)]\s+'), '');
      steps.add(text);
    }
    return steps;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildImageAppBar(),
          SliverToBoxAdapter(child: _buildContent()),
        ],
      ),
    );
  }

  /// A big photo at the top that shrinks into a normal app bar on scroll.
  Widget _buildImageAppBar() {
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return SliverAppBar(
      pinned: true,
      expandedHeight: (screenHeight * 0.42).clamp(260.0, 420.0),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: _CircleIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _CircleIconButton(
            icon: _isFavorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: _isFavorite ? const Color(0xFFE53935) : null,
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
            // Disabled until we have the full recipe, so we never save
            // an incomplete meal.
            onPressed: _meal.hasFullDetails ? _toggleFavorite : null,
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: FoodImage(url: _meal.imageUrl),
      ),
    );
  }

  Widget _buildContent() {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Name ----
          Text(_meal.name, style: textTheme.headlineLarge),
          const SizedBox(height: 14),

          // ---- Category / area / ingredient count ----
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_meal.category.isNotEmpty)
                _InfoChip(icon: Icons.restaurant_menu, text: _meal.category),
              if (_meal.area.isNotEmpty)
                _InfoChip(icon: Icons.public_rounded, text: _meal.area),
              if (_meal.ingredients.isNotEmpty)
                _InfoChip(
                  icon: Icons.kitchen_outlined,
                  text: '${_meal.ingredients.length} ingredients',
                ),
            ],
          ),

          // ---- Loading / error / full recipe ----
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: LoadingView(message: 'Loading recipe...'),
            )
          else if (_errorMessage != null)
            ErrorView(message: _errorMessage!, onRetry: _loadFullDetails)
          else
            ..._buildRecipe(),
        ],
      ),
    );
  }

  /// The video button, ingredients and instructions.
  List<Widget> _buildRecipe() {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<String> steps = _getInstructionSteps();

    return [
      // ---- YouTube button (only if a valid link exists) ----
      if (_meal.hasVideo) ...[
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD93025),
            ),
            onPressed: _openVideo,
            icon: const Icon(Icons.play_circle_fill_rounded),
            label: const Text('Watch video on YouTube'),
          ),
        ),
      ],

      // ---- Ingredients ----
      const SizedBox(height: 28),
      Text('Ingredients', style: textTheme.headlineSmall),
      const SizedBox(height: 12),
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppTheme.cardShadow(context),
        ),
        child: Column(
          children: [
            for (int i = 0; i < _meal.ingredients.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 72, endIndent: 16),
              _IngredientRow(ingredient: _meal.ingredients[i]),
            ],
          ],
        ),
      ),

      // ---- Instructions ----
      const SizedBox(height: 28),
      Text('Instructions', style: textTheme.headlineSmall),
      const SizedBox(height: 14),
      if (steps.isEmpty)
        Text('No instructions available.', style: textTheme.bodyMedium),
      for (int i = 0; i < steps.length; i++)
        _InstructionStep(number: i + 1, text: steps[i]),
    ];
  }
}

// -----------------------------------------------------------------------------
// Small private widgets used only on this screen
// -----------------------------------------------------------------------------

/// A white round button placed on top of the photo (back / favorite).
class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? iconColor;

  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor),
      ),
    );
  }
}

/// A rounded orange label with an icon, e.g. a globe icon + "British".
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.orange),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.orange,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// One line in the ingredients list: picture, name and measurement.
class _IngredientRow extends StatelessWidget {
  final Ingredient ingredient;

  const _IngredientRow({required this.ingredient});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 44,
              height: 44,
              child: FoodImage(url: ingredient.imageUrl, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 14),
          // The name gets 3 parts of the free width, the measure 2 parts.
          // Both are Expanded, so long texts wrap instead of overflowing.
          Expanded(
            flex: 3,
            child: Text(
              ingredient.name,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              ingredient.measure,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One numbered cooking step.
class _InstructionStep extends StatelessWidget {
  final int number;
  final String text;

  const _InstructionStep({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.orange,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
