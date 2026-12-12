/// One ingredient of a recipe together with its measurement,
/// for example: name = "Beef", measure = "1kg".
class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});

  /// TheMealDB also has a small picture for every ingredient.
  /// Uri.encodeComponent turns "Plain Flour" into "Plain%20Flour".
  String get imageUrl =>
      'https://www.themealdb.com/images/ingredients/${Uri.encodeComponent(name)}-small.png';
}

/// A meal (recipe) from TheMealDB.
///
/// The SAME class is used for two kinds of API responses:
///
/// 1. SHORT meal data from GET /filter.php?c=Beef
///    Only contains: idMeal, strMeal, strMealThumb
///
/// 2. FULL meal data from GET /lookup.php?i=52874 and GET /search.php?s=pie
///    Also contains: strCategory, strArea, strInstructions, strYoutube,
///    strIngredient1..20 and strMeasure1..20
///
/// Fields that are missing in the short version simply become empty
/// Strings / an empty list. Use [hasFullDetails] to check which kind we have.
class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area; // The country / cuisine, e.g. "British"
  final String instructions;
  final String youtubeUrl;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
  });

  /// Creates a [Meal] from a JSON map returned by TheMealDB.
  factory Meal.fromJson(Map<String, dynamic> json) {
    // --- Ingredients ---
    // TheMealDB does NOT send a list of ingredients. Instead it sends
    // 20 separate fields: strIngredient1 ... strIngredient20
    // and 20 matching fields: strMeasure1 ... strMeasure20.
    // Unused fields are empty ("") or null, so we skip those.
    final List<Ingredient> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final String name = json['strIngredient$i']?.toString().trim() ?? '';
      final String measure = json['strMeasure$i']?.toString().trim() ?? '';

      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Unknown meal',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString().trim() ?? '',
      youtubeUrl: json['strYoutube']?.toString().trim() ?? '',
      ingredients: ingredients,
    );
  }

  /// Converts this meal back into a JSON map.
  ///
  /// We use this to SAVE favorite meals with shared_preferences.
  /// The keys are exactly the same as TheMealDB uses, so the same
  /// [Meal.fromJson] can read the saved data back later.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': imageUrl,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strYoutube': youtubeUrl,
    };

    // Write the ingredients back as strIngredient1, strMeasure1, ...
    for (int i = 0; i < ingredients.length; i++) {
      json['strIngredient${i + 1}'] = ingredients[i].name;
      json['strMeasure${i + 1}'] = ingredients[i].measure;
    }
    return json;
  }

  /// True when we already have the complete recipe (instructions etc.).
  /// Meals from /filter.php return false, so the detail screen knows
  /// it must download the full recipe with /lookup.php.
  bool get hasFullDetails => instructions.isNotEmpty;

  /// A smaller version of the photo (TheMealDB supports adding "/small").
  /// Used in lists and grids so the app downloads less data.
  String get smallImageUrl => imageUrl.isEmpty ? '' : '$imageUrl/small';

  /// True when the meal has a usable YouTube link.
  bool get hasVideo {
    final Uri? uri = Uri.tryParse(youtubeUrl);
    return uri != null && uri.hasScheme && uri.host.contains('youtube');
  }
}
