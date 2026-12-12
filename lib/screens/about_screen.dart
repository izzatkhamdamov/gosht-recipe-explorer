import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

/// ABOUT SCREEN: student information and a short description of the app.
///
/// This screen never changes by itself, so a StatelessWidget is enough.
class AboutScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;

  const AboutScreen({super.key, required this.onToggleTheme});

  // ---- Student information (edit here) ----
  static const String studentName = 'Khamdamov Izzat';
  static const String studentId = '2024791267';
  // The picture shown in the circle at the top. It uses the GÖSHT logo;
  // to show a personal photo instead, add it to assets/images/ and
  // change this path (e.g. 'assets/images/profile.jpg').
  static const String profilePhotoPath = 'assets/images/gosht_logo.jpg';

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          // ---- Profile photo ----
          Center(child: _buildProfilePhoto()),
          const SizedBox(height: 18),

          // ---- Name and student ID ----
          Text(
            studentName,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Student ID: $studentId',
                style: TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ---- About the app ----
          _AboutCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.restaurant_menu_rounded,
                        color: AppColors.orange,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('GÖSHT', style: textTheme.titleLarge),
                          Text(
                            'Recipe Explorer App',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'GÖSHT helps you discover delicious recipes from around the '
                  'world. Browse meal categories, search for dishes, follow '
                  'ingredients and step-by-step instructions, and save your '
                  'favorite recipes to cook again later.',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---- Technologies ----
          _AboutCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Built with', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                const _InfoRow(
                  icon: Icons.flutter_dash,
                  text: 'Flutter & Dart',
                ),
                const _InfoRow(
                  icon: Icons.cloud_outlined,
                  text: 'TheMealDB API (themealdb.com)',
                ),
                const _InfoRow(icon: Icons.http_rounded, text: 'http package'),
                const _InfoRow(
                  icon: Icons.save_outlined,
                  text: 'shared_preferences for favorites',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---- Dark mode switch (bonus feature) ----
          _AboutCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              value: isDark,
              onChanged: (_) => onToggleTheme(),
            ),
          ),
        ],
      ),
    );
  }

  /// The round photo (the GÖSHT logo) with an orange-gold ring.
  /// If the image file is missing, the initials "KI" are shown instead,
  /// so the app never crashes because of a missing image.
  Widget _buildProfilePhoto() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AppColors.gold, AppColors.orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ClipOval(
        child: Image.asset(
          profilePhotoPath,
          width: 132,
          height: 132,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 132,
              height: 132,
              color: AppColors.orangeDark,
              alignment: Alignment.center,
              child: const Text(
                'KI',
                style: TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A white rounded card used for each section on this screen.
class _AboutCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _AboutCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow(context),
      ),
      child: child,
    );
  }
}

/// One line with an icon and a text, e.g. a cloud icon + "TheMealDB API".
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
