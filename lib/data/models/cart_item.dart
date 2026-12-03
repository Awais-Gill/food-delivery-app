import 'package:equatable/equatable.dart';
import 'food.dart';

class CartItem extends Equatable {
  final Food food;
  final FoodOption? selectedSize;
  final List<FoodOption> selectedAddons;
  final int quantity;

  const CartItem({
    required this.food,
    this.selectedSize,
    this.selectedAddons = const [],
    this.quantity = 1,
  });

  /// Composite key so same food with different size/addons stays distinct
  String get uniqueKey {
    final sizeId = selectedSize?.id ?? 'default';
    final addonIds = selectedAddons.map((a) => a.id).toList()..sort();
    return '${food.id}_${sizeId}_${addonIds.join('-')}';
  }

  double get unitPrice {
    final sizeDelta = selectedSize?.priceDelta ?? 0.0;
    final addonsTotal =
        selectedAddons.fold<double>(0.0, (sum, item) => sum + item.priceDelta);
    return food.basePrice + sizeDelta + addonsTotal;
  }

  double get totalPrice => unitPrice * quantity;

  CartItem copyWith({
    Food? food,
    FoodOption? selectedSize,
    List<FoodOption>? selectedAddons,
    int? quantity,
  }) {
    return CartItem(
      food: food ?? this.food,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      food: Food.fromJson(json['food'] as Map<String, dynamic>),
      selectedSize: json['selectedSize'] != null
          ? FoodOption.fromJson(json['selectedSize'] as Map<String, dynamic>)
          : null,
      selectedAddons: (json['selectedAddons'] as List<dynamic>?)
              ?.map((e) => FoodOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      quantity: json['quantity'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'food': food.toJson(),
        'selectedSize': selectedSize?.toJson(),
        'selectedAddons': selectedAddons.map((e) => e.toJson()).toList(),
        'quantity': quantity,
      };

  @override
  List<Object?> get props => [food, selectedSize, selectedAddons, quantity];
}