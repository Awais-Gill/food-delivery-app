import 'package:equatable/equatable.dart';
import 'package:food_delivery_app/data/models/cart_item.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';

class CartState extends Equatable {
  final Map<String, Restaurant> restaurants;
  final List<CartItem> items;
  final String? promoCode;
  final String? promoError;

  const CartState({
    this.restaurants = const {},
    this.items = const [],
    this.promoCode,
    this.promoError,
  });

  bool get isEmpty => items.isEmpty;

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);

  double get _rawDeliveryFee {
    if (items.isEmpty || restaurants.isEmpty) return 0.0;
    final activeRestaurantIds = items.map((e) => e.food.restaurantId).toSet();
    return activeRestaurantIds.fold<double>(0.0, (sum, rId) {
      final fee = restaurants[rId]?.deliveryFee ?? 0.0;
      return sum + fee;
    });
  }

  double get deliveryFee {
    if (items.isEmpty) return 0.0;
    if (promoCode == 'FREEDEL') return 0.0;
    return _rawDeliveryFee;
  }

  double get discount {
    if (items.isEmpty || promoCode == null) return 0.0;
    switch (promoCode) {
      case 'WELCOME30':
        return subtotal * 0.30;
      case 'FEAST20':
        return subtotal * 0.20;
      case 'SWEET10':
        return subtotal * 0.10;
      case 'FREEDEL':
        return 0.0;
      default:
        return 0.0;
    }
  }

  double get total {
    final raw = (subtotal - discount) + deliveryFee;
    return raw < 0 ? 0.0 : raw;
  }

  /// Cart items grouped by the restaurant they belong to.
  Map<String, List<CartItem>> get itemsByRestaurant {
    final map = <String, List<CartItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.food.restaurantId, () => []).add(item);
    }
    return map;
  }

  /// Sum of item prices for one restaurant.
  double subtotalFor(String restaurantId) =>
      (itemsByRestaurant[restaurantId] ?? const <CartItem>[])
          .fold<double>(0.0, (sum, i) => sum + i.totalPrice);

  /// Delivery fee for one restaurant (zero when FREEDEL is applied).
  double deliveryFeeFor(String restaurantId) => promoCode == 'FREEDEL'
      ? 0.0
      : (restaurants[restaurantId]?.deliveryFee ?? 0.0);

  CartState copyWith({
    Map<String, Restaurant>? restaurants,
    List<CartItem>? items,
    String? promoCode,
    bool clearPromo = false,
    String? promoError,
    bool clearPromoError = false,
  }) {
    return CartState(
      restaurants: restaurants ?? this.restaurants,
      items: items ?? this.items,
      promoCode: clearPromo ? null : (promoCode ?? this.promoCode),
      promoError: clearPromoError ? null : (promoError ?? this.promoError),
    );
  }

  Map<String, dynamic> toJson() => {
        'restaurants': restaurants.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'items': items.map((e) => e.toJson()).toList(),
        'promoCode': promoCode,
      };

  factory CartState.fromJson(Map<String, dynamic> json) {
    final rawRestaurants =
        json['restaurants'] as Map<String, dynamic>? ?? const {};
    final parsedRestaurants = rawRestaurants.map(
      (key, value) => MapEntry(
        key,
        Restaurant.fromJson(Map<String, dynamic>.from(value as Map)),
      ),
    );

    return CartState(
      restaurants: parsedRestaurants,
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      promoCode: json['promoCode'] as String?,
    );
  }

  @override
  List<Object?> get props => [restaurants, items, promoCode, promoError];
}