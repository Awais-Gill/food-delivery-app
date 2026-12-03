import '../mock/mock_data_loader.dart';
import '../models/food.dart';
import '../models/restaurant.dart';

class CatalogData {
  final List<String> categories;
  final List promos;
  final List<Restaurant> restaurants;
  final List<Food> popularFoods;
  final List<Food> allFoods;

  const CatalogData({
    required this.categories,
    required this.promos,
    required this.restaurants,
    required this.popularFoods,
    required this.allFoods,
  });
}

class CatalogRepository {
  final Duration delay;
  final bool simulateError;

  const CatalogRepository({
    this.delay = const Duration(milliseconds: 500),
    this.simulateError = false,
  });

  // Baad mein yahan database / API call aa sakti hai
  Future<CatalogData> getHomeCatalog() async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (simulateError) {
      throw Exception('Failed to load catalog data.');
    }

    final dataset = await MockDataLoader.load();
    final popular = dataset.foods.where((f) => f.isPopular).toList();

    return CatalogData(
      categories: dataset.categories,
      promos: dataset.promos,
      restaurants: dataset.restaurants,
      popularFoods: popular,
      allFoods: dataset.foods,
    );
  }

  Future<List<Food>> searchFoods({
    required String query,
    String? category,
    bool vegOnly = false,
    double? maxPrice,
    double? minRating,
  }) async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (simulateError) {
      throw Exception('Search failed. Please try again.');
    }

    final dataset = await MockDataLoader.load();
    final q = query.trim().toLowerCase();

    return dataset.foods.where((food) {
      final matchesQuery = q.isEmpty ||
          food.name.toLowerCase().contains(q) ||
          food.description.toLowerCase().contains(q) ||
          food.category.toLowerCase().contains(q);

      final matchesCategory = category == null ||
          category.isEmpty ||
          category.toLowerCase() == 'all' ||
          food.category.toLowerCase() == category.toLowerCase();

      final matchesVeg = !vegOnly || food.isVeg;
      final matchesPrice = maxPrice == null || food.basePrice <= maxPrice;
      final matchesRating = minRating == null || food.rating >= minRating;

      return matchesQuery &&
          matchesCategory &&
          matchesVeg &&
          matchesPrice &&
          matchesRating;
    }).toList();
  }
}