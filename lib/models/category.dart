/// A meal category from TheMealDB, for example "Beef" or "Dessert".
///
/// Data comes from: GET /categories.php
///
/// Example JSON for ONE category:
/// {
///   "idCategory": "1",
///   "strCategory": "Beef",
///   "strCategoryThumb": "https://www.themealdb.com/images/category/beef.png",
///   "strCategoryDescription": "Beef is the culinary name for meat from cattle..."
/// }
class Category {
  final String id;
  final String name;
  final String imageUrl;
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });

  /// Creates a [Category] from a JSON map.
  ///
  /// The API might send `null` for any field, so every value is read with
  /// `?.toString() ?? ''`. This means:
  ///   - if the value exists -> convert it to a String
  ///   - if the value is null -> use an empty String instead
  /// That way the app never crashes because of a missing field.
  factory Category.fromJson(Map<String, dynamic> json) {
    final String rawDescription =
        json['strCategoryDescription']?.toString() ?? '';

    return Category(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory']?.toString() ?? 'Unknown',
      imageUrl: json['strCategoryThumb']?.toString() ?? '',
      // The descriptions come from Wikipedia and contain reference
      // markers like "[1]" or "[2]". We remove them for a cleaner look.
      description: rawDescription.replaceAll(RegExp(r'\[\d+\]'), '').trim(),
    );
  }
}
