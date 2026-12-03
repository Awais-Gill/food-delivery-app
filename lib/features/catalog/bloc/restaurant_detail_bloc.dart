import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';
import 'package:food_delivery_app/data/repositories/catalog_repository.dart';
import 'restaurant_detail_event.dart';
import 'restaurant_detail_state.dart';

class RestaurantDetailBloc
    extends Bloc<RestaurantDetailEvent, RestaurantDetailState> {
  final CatalogRepository repository;

  RestaurantDetailBloc({required this.repository})
      : super(const RestaurantDetailState()) {
    on<LoadRestaurantMenu>(_onLoadRestaurantMenu);
    on<ChangeMenuCategory>(_onChangeMenuCategory);
    on<ToggleVegOnly>(_onToggleVegOnly);
  }

  Future<void> _onLoadRestaurantMenu(
    LoadRestaurantMenu event,
    Emitter<RestaurantDetailState> emit,
  ) async {
    emit(state.copyWith(status: RestaurantDetailStatus.loading));
    try {
      final catalog = await repository.getHomeCatalog();

      final Restaurant restaurant = catalog.restaurants.firstWhere(
        (r) => r.id == event.restaurantId,
      );

      final List<Food> foods = catalog.allFoods
          .where((f) => f.restaurantId == event.restaurantId)
          .toList();

      emit(
        state.copyWith(
          status: RestaurantDetailStatus.loaded,
          restaurant: restaurant,
          allFoods: foods,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: RestaurantDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onChangeMenuCategory(
    ChangeMenuCategory event,
    Emitter<RestaurantDetailState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  void _onToggleVegOnly(
    ToggleVegOnly event,
    Emitter<RestaurantDetailState> emit,
  ) {
    emit(state.copyWith(onlyVeg: event.onlyVeg));
  }
}