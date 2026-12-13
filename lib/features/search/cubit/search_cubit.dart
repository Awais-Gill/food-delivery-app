import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';

/// Pure matching helpers (easy to unit test without a Cubit).
List<Restaurant> matchRestaurants(List<Restaurant> all, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return all.where((r) {
    return r.name.toLowerCase().contains(q) ||
        r.cuisine.toLowerCase().contains(q) ||
        r.menuCategories.any((c) => c.toLowerCase().contains(q));
  }).toList();
}

List<Food> matchFoods(List<Food> all, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return all.where((f) {
    return f.name.toLowerCase().contains(q) ||
        f.category.toLowerCase().contains(q) ||
        f.description.toLowerCase().contains(q);
  }).toList();
}

class SearchState extends Equatable {
  final String query;
  final bool isSearching;
  final List<Restaurant> restaurants;
  final List<Food> foods;

  const SearchState({
    this.query = '',
    this.isSearching = false,
    this.restaurants = const [],
    this.foods = const [],
  });

  bool get hasQuery => query.trim().isNotEmpty;
  bool get hasResults => restaurants.isNotEmpty || foods.isNotEmpty;

  SearchState copyWith({
    String? query,
    bool? isSearching,
    List<Restaurant>? restaurants,
    List<Food>? foods,
  }) {
    return SearchState(
      query: query ?? this.query,
      isSearching: isSearching ?? this.isSearching,
      restaurants: restaurants ?? this.restaurants,
      foods: foods ?? this.foods,
    );
  }

  @override
  List<Object?> get props => [query, isSearching, restaurants, foods];
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit({
    required List<Restaurant> restaurants,
    required List<Food> foods,
    this.debounce = const Duration(milliseconds: 350),
  })  : _restaurants = restaurants,
        _foods = foods,
        super(const SearchState());

  final List<Restaurant> _restaurants;
  final List<Food> _foods;
  final Duration debounce;
  Timer? _timer;

  void onQueryChanged(String raw) {
    _timer?.cancel();

    if (raw.trim().isEmpty) {
      emit(const SearchState());
      return;
    }

    // Show the typed text right away; results follow after the debounce.
    emit(state.copyWith(query: raw, isSearching: true));

    _timer = Timer(debounce, () {
      if (isClosed) return;
      emit(
        SearchState(
          query: raw,
          isSearching: false,
          restaurants: matchRestaurants(_restaurants, raw),
          foods: matchFoods(_foods, raw),
        ),
      );
    });
  }

  void clear() => onQueryChanged('');

  String restaurantNameFor(String restaurantId) {
    for (final r in _restaurants) {
      if (r.id == restaurantId) return r.name;
    }
    return '';
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}