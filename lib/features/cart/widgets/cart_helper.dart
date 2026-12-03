import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_bloc.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_event.dart';

Future<bool> handleAddToCartWithConflictCheck({
  required BuildContext context,
  required Restaurant restaurant,
  required Food food,
  FoodOption? selectedSize,
  List<FoodOption> selectedAddons = const [],
  int quantity = 1,
}) async {
  context.read<CartBloc>().add(
        AddItemToCart(
          restaurant: restaurant,
          food: food,
          selectedSize: selectedSize,
          selectedAddons: selectedAddons,
          quantity: quantity,
        ),
      );
  return true;
}