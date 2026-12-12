import 'package:material_ui/material_ui.dart';

import 'favorites_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';

/// The main screen with the bottom navigation bar and 3 tabs:
/// Home, Search and Favorites.
class MainScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const MainScreen({super.key, required this.onToggleTheme});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  /// Which tab is selected: 0 = Home, 1 = Search, 2 = Favorites.
  int _selectedIndex = 0;

  /// Increased every time the Favorites tab is opened (see below).
  int _favoritesRefreshCount = 0;

  void _onTabSelected(int index) {
    setState(() {
      if (index == 2) {
        // The user may have added/removed favorites on another tab.
        // Giving FavoritesScreen a NEW key makes Flutter create a fresh
        // FavoritesScreen, which reloads the favorites from storage.
        _favoritesRefreshCount++;
      }
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps all tabs alive and shows only one of them.
      // So switching tabs does NOT reload the categories or lose the
      // search results -> no unnecessary API requests.
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(onToggleTheme: widget.onToggleTheme),
          const SearchScreen(),
          FavoritesScreen(key: ValueKey(_favoritesRefreshCount)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.manage_search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
