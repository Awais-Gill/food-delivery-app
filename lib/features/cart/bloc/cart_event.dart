import 'package:equatable/equatable.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class AddItemToCart extends CartEvent {
  final Restaurant restaurant;
  final Food food;
  final FoodOption? selectedSize;
  final List<FoodOption> selectedAddons;
  final int quantity;

  const AddItemToCart({
    required this.restaurant,
    required this.food,
    this.selectedSize,
    this.selectedAddons = const [],
    this.quantity = 1,
  });

  @override
  List<Object?> get props => [
        restaurant,
        food,
        selectedSize,
        selectedAddons,
        quantity,
      ];
}

class UpdateCartItemQuantity extends CartEvent {
  final String uniqueKey;
  final int quantity;

  const UpdateCartItemQuantity({
    required this.uniqueKey,
    required this.quantity,
  });

  @override
  List<Object?> get props => [uniqueKey, quantity];
}

class RemoveCartItem extends CartEvent {
  final String uniqueKey;

  const RemoveCartItem(this.uniqueKey);

  @override
  List<Object?> get props => [uniqueKey];
}

class ApplyPromoCode extends CartEvent {
  final String code;

  const ApplyPromoCode(this.code);

  @override
  List<Object?> get props => [code];
}

class ClearCart extends CartEvent {
  const ClearCart();
}