import 'package:food_delivery_app/data/models/restaurant.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:food_delivery_app/data/models/cart_item.dart';

import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends HydratedBloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddItemToCart>(_onAddItemToCart);
    on<UpdateCartItemQuantity>(_onUpdateQuantity);
    on<RemoveCartItem>(_onRemoveItem);
    on<ApplyPromoCode>(_onApplyPromoCode);
    on<ClearCart>(_onClearCart);
  }

  void _onAddItemToCart(AddItemToCart event, Emitter<CartState> emit) {
    final updatedItems = List<CartItem>.from(state.items);
    final updatedRestaurants = Map<String, Restaurant>.from(state.restaurants)
      ..[event.restaurant.id] = event.restaurant;

    final incomingItem = CartItem(
      food: event.food,
      selectedSize: event.selectedSize,
      selectedAddons: event.selectedAddons,
      quantity: event.quantity,
    );

    final existingIndex = updatedItems.indexWhere(
      (item) => item.uniqueKey == incomingItem.uniqueKey,
    );

    if (existingIndex != -1) {
      final existing = updatedItems[existingIndex];
      updatedItems[existingIndex] = existing.copyWith(
        quantity: existing.quantity + event.quantity,
      );
    } else {
      updatedItems.add(incomingItem);
    }

    emit(
      state.copyWith(
        restaurants: updatedRestaurants,
        items: updatedItems,
        clearPromoError: true,
      ),
    );
  }

  void _onUpdateQuantity(
    UpdateCartItemQuantity event,
    Emitter<CartState> emit,
  ) {
    if (event.quantity <= 0) {
      add(RemoveCartItem(event.uniqueKey));
      return;
    }

    final updated = state.items.map((item) {
      if (item.uniqueKey == event.uniqueKey) {
        return item.copyWith(quantity: event.quantity);
      }
      return item;
    }).toList();

    emit(state.copyWith(items: updated));
  }

  void _onRemoveItem(RemoveCartItem event, Emitter<CartState> emit) {
    final updated = state.items
        .where((item) => item.uniqueKey != event.uniqueKey)
        .toList();

    if (updated.isEmpty) {
      emit(const CartState());
    } else {
      emit(state.copyWith(items: updated));
    }
  }

  void _onApplyPromoCode(ApplyPromoCode event, Emitter<CartState> emit) {
    final normalized = event.code.trim().toUpperCase();
    const validCodes = {'WELCOME30', 'FREEDEL', 'FEAST20', 'SWEET10'};

    if (normalized.isEmpty) {
      emit(state.copyWith(clearPromo: true, clearPromoError: true));
      return;
    }

    if (!validCodes.contains(normalized)) {
      emit(
        state.copyWith(
          clearPromo: true,
          promoError: 'Invalid promo code. Try WELCOME30 or FREEDEL.',
        ),
      );
      return;
    }

    emit(state.copyWith(promoCode: normalized, clearPromoError: true));
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    emit(const CartState());
  }

  @override
  CartState? fromJson(Map<String, dynamic> json) {
    try {
      return CartState.fromJson(json);
    } catch (_) {
      return const CartState();
    }
  }

  @override
  Map<String, dynamic>? toJson(CartState state) => state.toJson();
}
