import 'package:equatable/equatable.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';

enum RestaurantDetailStatus { initial, loading, loaded, failure }

class RestaurantDetailState extends Equatable {
  final RestaurantDetailStatus status;
  final Restaurant? restaurant;
  final List<Food> allFoods;
  final String selectedCategory;
  final bool onlyVeg;
  final String? errorMessage;

  const RestaurantDetailState({
    this.status = RestaurantDetailStatus.initial,
    this.restaurant,
    this.allFoods = const [],
    this.selectedCategory = 'All',
    this.onlyVeg = false,
    this.errorMessage,
  });

  List<Food> get filteredFoods {
    return allFoods.where((item) {
      final matchesCategory =
          selectedCategory == 'All' || item.category == selectedCategory;
      final matchesVeg = !onlyVeg || item.isVeg;
      return matchesCategory && matchesVeg;
    }).toList();
  }

  RestaurantDetailState copyWith({
    RestaurantDetailStatus? status,
    Restaurant? restaurant,
    List<Food>? allFoods,
    String? selectedCategory,
    bool? onlyVeg,
    String? errorMessage,
  }) {
    return RestaurantDetailState(
      status: status ?? this.status,
      restaurant: restaurant ?? this.restaurant,
      allFoods: allFoods ?? this.allFoods,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      onlyVeg: onlyVeg ?? this.onlyVeg,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        restaurant,
        allFoods,
        selectedCategory,
        onlyVeg,
        errorMessage,
      ];
}