import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_views.dart';
import 'meal_detail_screen.dart';

/// Shows all meals of ONE category, e.g. all "Dessert" recipes.
///
/// The category is PASSED IN from the Home screen through the constructor:
///   MealListScreen(category: category)
/// Inside the State class we read it with `widget.category`.
class MealListScreen extends StatefulWidget {
  final Category category;

  const MealListScreen({super.key, required this.category});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi _api = MealApi();

  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _isLoading = _meals.isEmpty;
      _errorMessage = null;
    });

    try {
      final List<Meal> meals = await _api.fetchMealsByCategory(
        widget.category.name,
      );
      if (!mounted) return;

      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      final String message = error is MealApiException
          ? error.message
          : 'Something went wrong. Please try again.';

      if (_meals.isEmpty) {
        setState(() {
          _errorMessage = message;
          _isLoading = false;
        });
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  /// Meals from filter.php only have an id, name and image.
  /// The detail screen will download the full recipe itself.
  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MealDetailScreen(meal: meal)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return LoadingView(message: 'Loading ${widget.category.name} recipes...');
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadMeals);
    }

    if (_meals.isEmpty) {
      return const EmptyView(
        icon: Icons.no_meals_rounded,
        title: 'No recipes yet',
        message: 'This category does not have any recipes.',
      );
    }

    final TextTheme textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: _loadMeals,
      child: CustomScrollView(
        slivers: [
          // ---- Short description + number of recipes ----
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.category.description.isNotEmpty) ...[
                    Text(
                      widget.category.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    '${_meals.length} recipes',
                    style: textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),

          // ---- Grid of meals ----
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverGrid.builder(
              gridDelegate: MealCard.gridDelegate,
              itemCount: _meals.length,
              itemBuilder: (context, index) {
                final Meal meal = _meals[index];
                return MealCard(meal: meal, onTap: () => _openMeal(meal));
              },
            ),
          ),
        ],
      ),
    );
  }
}
