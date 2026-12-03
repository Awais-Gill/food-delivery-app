import 'package:equatable/equatable.dart';

abstract class RestaurantDetailEvent extends Equatable {
  const RestaurantDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadRestaurantMenu extends RestaurantDetailEvent {
  final String restaurantId;

  const LoadRestaurantMenu({required this.restaurantId});

  @override
  List<Object?> get props => [restaurantId];
}

class ChangeMenuCategory extends RestaurantDetailEvent {
  final String category;

  const ChangeMenuCategory(this.category);

  @override
  List<Object?> get props => [category];
}

class ToggleVegOnly extends RestaurantDetailEvent {
  final bool onlyVeg;

  const ToggleVegOnly(this.onlyVeg);

  @override
  List<Object?> get props => [onlyVeg];
}