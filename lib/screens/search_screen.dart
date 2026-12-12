import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_views.dart';
import 'meal_detail_screen.dart';

/// SEARCH TAB: type a meal name and press search.
///
/// The screen can be in one of these states:
///   1. Nothing searched yet   -> show tips and suggestion chips
///   2. Loading                -> spinner
///   3. Error                  -> message + "Try again"
///   4. No results             -> friendly "nothing found" message
///   5. Results                -> grid of meals
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();

  /// A controller lets us read and change the text inside the TextField.
  final TextEditingController _searchController = TextEditingController();

  List<Meal> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _lastSearchedText = ''; // Empty = the user has not searched yet.

  // Quick ideas shown before the first search.
  static const List<String> _suggestions = [
    'Chicken',
    'Pasta',
    'Soup',
    'Cake',
    'Curry',
    'Salad',
  ];

  /// Controllers must be disposed when the screen is destroyed
  /// to free memory.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final String text = _searchController.text.trim();

    // Empty input: do NOT call the API, just tell the user.
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type a meal name first.')),
      );
      return;
    }

    FocusScope.of(context).unfocus(); // Hide the keyboard.

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _lastSearchedText = text;
    });

    try {
      final List<Meal> results = await _api.searchMeals(text);

      // Ignore this answer if the user started a NEWER search meanwhile.
      if (!mounted || text != _lastSearchedText) return;

      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || text != _lastSearchedText) return;
      setState(() {
        _errorMessage = error is MealApiException
            ? error.message
            : 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
  }

  /// Called when a suggestion chip is tapped.
  void _searchFor(String text) {
    _searchController.text = text;
    _search();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _results = [];
      _errorMessage = null;
      _isLoading = false;
      _lastSearchedText = '';
    });
  }

  /// Search results already contain the FULL recipe,
  /// so the detail screen will not need another API call.
  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MealDetailScreen(meal: meal)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search'), titleSpacing: 20),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search, // Keyboard shows "Search".
        onSubmitted: (_) => _search(),
        // Rebuild so the clear (x) button appears/disappears while typing.
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search recipes, e.g. "pie"',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _clearSearch,
                ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const LoadingView(message: 'Searching recipes...');
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _search);
    }

    // The user has not searched yet.
    if (_lastSearchedText.isEmpty) {
      return EmptyView(
        icon: Icons.manage_search_rounded,
        title: 'Find your next meal',
        message: 'Search by the name of a dish, or try one of these:',
        action: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String suggestion in _suggestions)
              ActionChip(
                label: Text(suggestion),
                onPressed: () => _searchFor(suggestion),
              ),
          ],
        ),
      );
    }

    if (_results.isEmpty) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No recipes found',
        message:
            'We could not find anything for "$_lastSearchedText".\n'
            'Try a different or shorter word.',
      );
    }

    return CustomScrollView(
      // Hide the keyboard when the user scrolls the results.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: Text(
              '${_results.length} results for "$_lastSearchedText"',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverGrid.builder(
            gridDelegate: MealCard.gridDelegate,
            itemCount: _results.length,
            itemBuilder: (context, index) {
              final Meal meal = _results[index];
              return MealCard(meal: meal, onTap: () => _openMeal(meal));
            },
          ),
        ),
      ],
    );
  }
}
