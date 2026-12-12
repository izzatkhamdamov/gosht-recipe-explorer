import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/category_card.dart';
import '../widgets/status_views.dart';
import 'about_screen.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

/// HOME TAB: a welcome headline, a "random recipe" card,
/// and a grid with all meal categories.
///
/// This is a StatefulWidget because its content CHANGES over time:
/// first it is loading, then it shows categories (or an error).
/// Every time we change a state variable we call setState(), which tells
/// Flutter to run build() again and redraw the screen.
class HomeScreen extends StatefulWidget {
  /// Switches between light and dark mode (handled in main.dart).
  final VoidCallback onToggleTheme;

  const HomeScreen({super.key, required this.onToggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _api = MealApi();

  // ---- State variables ----
  List<Category> _categories = [];
  bool _isLoading = true;
  String? _errorMessage; // null = no error
  bool _isLoadingRandomMeal = false;

  /// initState() runs ONCE when the screen is created.
  /// It is the right place to start loading data.
  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  /// Downloads the categories. Also used by "Try again" and pull-to-refresh.
  Future<void> _loadCategories() async {
    setState(() {
      // Show the big spinner only if we have nothing to show yet.
      _isLoading = _categories.isEmpty;
      _errorMessage = null;
    });

    try {
      // "await" pauses this function until the data has arrived,
      // without freezing the app.
      final List<Category> categories = await _api.fetchCategories();

      // The user may have left the screen while we were waiting.
      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      final String message = error is MealApiException
          ? error.message
          : 'Something went wrong. Please try again.';

      if (_categories.isEmpty) {
        setState(() {
          _errorMessage = message;
          _isLoading = false;
        });
      } else {
        // We still have the old categories, so just show a short message.
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  /// Opens the list of meals for a category.
  /// We PASS DATA to the next screen through its constructor.
  void _openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealListScreen(category: category),
      ),
    );
  }

  /// Bonus feature: downloads a random meal and opens its details.
  Future<void> _openRandomMeal() async {
    setState(() => _isLoadingRandomMeal = true);

    try {
      final Meal? meal = await _api.fetchRandomMeal();
      if (!mounted) return;

      if (meal != null) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MealDetailScreen(meal: meal)),
        );
      }
    } catch (error) {
      if (!mounted) return;
      final String message = error is MealApiException
          ? error.message
          : 'Could not load a random recipe.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    if (mounted) {
      setState(() => _isLoadingRandomMeal = false);
    }
  }

  void _openAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AboutScreen(onToggleTheme: widget.onToggleTheme),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/gosht_logo.jpg',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('GÖSHT', style: TextStyle(letterSpacing: 1.5)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'About',
            onPressed: _openAbout,
            icon: const Icon(Icons.info_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
    );
  }

  /// Chooses what to show: loading, error, empty, or the categories.
  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView(message: 'Loading categories...');
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadCategories);
    }

    if (_categories.isEmpty) {
      return EmptyView(
        icon: Icons.restaurant_menu_rounded,
        title: 'No categories found',
        message: 'Please try again in a moment.',
        action: FilledButton(
          onPressed: _loadCategories,
          child: const Text('Reload'),
        ),
      );
    }

    // RefreshIndicator = pull down to reload (bonus feature).
    // CustomScrollView lets us put normal widgets and a grid in ONE
    // scrollable page. Each part of it is called a "sliver".
    return RefreshIndicator(
      onRefresh: _loadCategories,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildRandomMealCard()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
              child: Text(
                'Categories',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverGrid.builder(
              // Responsive: each card is at most 180px wide, so small phones
              // get 2 columns and bigger screens get more.
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                childAspectRatio: 1.05,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final Category category = _categories[index];
                return CategoryCard(
                  category: category,
                  onTap: () => _openCategory(category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HELLO, FOOD LOVER',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.orange,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'What would you like\nto cook today?',
            style: textTheme.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Explore ${_categories.length} categories of recipes '
            'from all around the world.',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// The orange "Surprise me" card (random meal bonus feature).
  Widget _buildRandomMealCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.orange, AppColors.orangeDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Feeling adventurous?',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Try a random recipe',
                  style: TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.orangeDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                  ),
                  // null disables the button while loading.
                  onPressed: _isLoadingRandomMeal ? null : _openRandomMeal,
                  icon: _isLoadingRandomMeal
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.shuffle_rounded),
                  label: const Text('Surprise me'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
        ],
      ),
    );
  }
}
