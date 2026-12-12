import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_views.dart';
import 'meal_detail_screen.dart';

/// FAVORITES TAB: all meals the user saved with the heart button.
///
/// Favorites are read from shared_preferences, so they are still here
/// after the app is closed and opened again.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _favoritesStorage = FavoritesStorage();

  List<Meal> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final List<Meal> favorites = await _favoritesStorage.loadFavorites();
    if (!mounted) return;
    setState(() {
      _favorites = favorites;
      _isLoading = false;
    });
  }

  /// Opens the recipe. Saved favorites contain the full recipe,
  /// so this even works without internet (except for the photos).
  Future<void> _openMeal(Meal meal) async {
    // "await Navigator.push" waits until the user comes BACK.
    // The user might have removed the favorite on the detail screen,
    // so we reload the list afterwards.
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MealDetailScreen(meal: meal)),
    );
    _loadFavorites();
  }

  Future<void> _removeFavorite(Meal meal) async {
    await _favoritesStorage.removeFavorite(meal.id);
    await _loadFavorites();
    if (!mounted) return;

    // Show a message with an UNDO button.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.name} removed from favorites'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            await _favoritesStorage.addFavorite(meal);
            _loadFavorites();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites'), titleSpacing: 20),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView(message: 'Loading favorites...');
    }

    if (_favorites.isEmpty) {
      return const EmptyView(
        icon: Icons.favorite_border_rounded,
        title: 'No favorites yet',
        message:
            'Tap the heart on any recipe to save it here.\n'
            'Your favorites stay saved even after closing the app.',
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: Text(
              _favorites.length == 1
                  ? '1 saved recipe'
                  : '${_favorites.length} saved recipes',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverGrid.builder(
            gridDelegate: MealCard.gridDelegate,
            itemCount: _favorites.length,
            itemBuilder: (context, index) {
              final Meal meal = _favorites[index];
              return MealCard(
                meal: meal,
                onTap: () => _openMeal(meal),
                onRemove: () => _removeFavorite(meal),
              );
            },
          ),
        ),
      ],
    );
  }
}
