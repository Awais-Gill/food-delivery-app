import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';
import 'package:food_delivery_app/data/repositories/catalog_repository.dart';

// --- EVENTS ---
abstract class FoodDetailEvent extends Equatable {
  const FoodDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadFoodDetail extends FoodDetailEvent {
  final String foodId;

  const LoadFoodDetail(this.foodId);

  @override
  List<Object?> get props => [foodId];
}

// --- STATE ---
enum FoodDetailStatus { initial, loading, loaded, failure }

class FoodDetailState extends Equatable {
  final FoodDetailStatus status;
  final Food? food;
  final Restaurant? restaurant;
  final String? errorMessage;

  const FoodDetailState({
    this.status = FoodDetailStatus.initial,
    this.food,
    this.restaurant,
    this.errorMessage,
  });

  FoodDetailState copyWith({
    FoodDetailStatus? status,
    Food? food,
    Restaurant? restaurant,
    String? errorMessage,
  }) {
    return FoodDetailState(
      status: status ?? this.status,
      food: food ?? this.food,
      restaurant: restaurant ?? this.restaurant,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, food, restaurant, errorMessage];
}

// --- BLOC ---
class FoodDetailBloc extends Bloc<FoodDetailEvent, FoodDetailState> {
  final CatalogRepository repository;

  FoodDetailBloc({required this.repository}) : super(const FoodDetailState()) {
    on<LoadFoodDetail>(_onLoadFoodDetail);
  }

  Future<void> _onLoadFoodDetail(
    LoadFoodDetail event,
    Emitter<FoodDetailState> emit,
  ) async {
    emit(state.copyWith(status: FoodDetailStatus.loading));
    try {
      final catalog = await repository.getHomeCatalog();
      final food = catalog.allFoods.firstWhere((f) => f.id == event.foodId);
      final restaurant = catalog.restaurants.firstWhere(
        (r) => r.id == food.restaurantId,
      );

      emit(
        state.copyWith(
          status: FoodDetailStatus.loaded,
          food: food,
          restaurant: restaurant,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: FoodDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}