import 'package:equatable/equatable.dart';
import '../../../data/models/food.dart';
import '../../../data/models/restaurant.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<String> categories;
  final String selectedCategory;
  final List promos;
  final List<Food> popularFoods;
  final List<Restaurant> restaurants;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.categories = const [],
    this.selectedCategory = 'All',
    this.promos = const [],
    this.popularFoods = const [],
    this.restaurants = const [],
    this.errorMessage,
  });

  List<Food> get filteredPopularFoods {
    if (selectedCategory.toLowerCase() == 'all') return popularFoods;
    return popularFoods
        .where((f) => f.category.toLowerCase() == selectedCategory.toLowerCase())
        .toList();
  }

  List<Restaurant> get filteredRestaurants {
    if (selectedCategory.toLowerCase() == 'all') return restaurants;
    return restaurants
        .where(
          (r) => r.menuCategories
              .any((c) => c.toLowerCase() == selectedCategory.toLowerCase()),
        )
        .toList();
  }

  HomeState copyWith({
    HomeStatus? status,
    List<String>? categories,
    String? selectedCategory,
    List? promos,
    List<Food>? popularFoods,
    List<Restaurant>? restaurants,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      promos: promos ?? this.promos,
      popularFoods: popularFoods ?? this.popularFoods,
      restaurants: restaurants ?? this.restaurants,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        categories,
        selectedCategory,
        promos,
        popularFoods,
        restaurants,
        errorMessage,
      ];
}
