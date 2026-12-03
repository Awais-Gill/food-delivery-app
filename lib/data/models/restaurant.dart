import 'package:equatable/equatable.dart';

class FoodSize extends Equatable {
  final String id;
  final String name;
  final double priceDelta;

  const FoodSize({
    required this.id,
    required this.name,
    required this.priceDelta,
  });

  factory FoodSize.fromJson(Map<String, dynamic> json) {
    return FoodSize(
      id: json['id'] as String,
      name: json['name'] as String,
      priceDelta: (json['priceDelta'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'priceDelta': priceDelta,
      };

  @override
  List<Object?> get props => [id, name, priceDelta];
}

class FoodAddon extends Equatable {
  final String id;
  final String name;
  final double priceDelta;

  const FoodAddon({
    required this.id,
    required this.name,
    required this.priceDelta,
  });

  factory FoodAddon.fromJson(Map<String, dynamic> json) {
    return FoodAddon(
      id: json['id'] as String,
      name: json['name'] as String,
      priceDelta: (json['priceDelta'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'priceDelta': priceDelta,
      };

  @override
  List<Object?> get props => [id, name, priceDelta];
}

class Restaurant extends Equatable {
  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final int reviewCount;
  final String deliveryTime; // e.g., "25-35 min"
  final double deliveryFee;
  final int priceLevel; // 1 = $, 2 = $$, 3 = $$$
  final bool isPureVeg;
  final String imageUrl;
  final List<String> menuCategories;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.priceLevel,
    this.isPureVeg = false,
    required this.imageUrl,
    this.menuCategories = const [],
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'] as String,
      name: json['name'] as String,
      cuisine: json['cuisine'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int? ?? 0,
      deliveryTime: json['deliveryTime'] as String,
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      priceLevel: json['priceLevel'] as int? ?? 2,
      isPureVeg: json['isPureVeg'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String,
      menuCategories: (json['menuCategories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'cuisine': cuisine,
        'rating': rating,
        'reviewCount': reviewCount,
        'deliveryTime': deliveryTime,
        'deliveryFee': deliveryFee,
        'priceLevel': priceLevel,
        'isPureVeg': isPureVeg,
        'imageUrl': imageUrl,
        'menuCategories': menuCategories,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        cuisine,
        rating,
        reviewCount,
        deliveryTime,
        deliveryFee,
        priceLevel,
        isPureVeg,
        imageUrl,
        menuCategories,
      ];
}

class FoodItem extends Equatable {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double basePrice;
  final String imageUrl;
  final String category;
  final bool isVeg;
  final bool isPopular;
  final double rating;
  final List<FoodSize> sizes;
  final List<FoodAddon> addons;

  const FoodItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.imageUrl,
    required this.category,
    required this.isVeg,
    required this.isPopular,
    required this.rating,
    required this.sizes,
    required this.addons,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      basePrice: (json['basePrice'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      category: json['category'] as String,
      isVeg: json['isVeg'] as bool? ?? false,
      isPopular: json['isPopular'] as bool? ?? false,
      rating: (json['rating'] as num).toDouble(),
      sizes: (json['sizes'] as List? ?? const [])
          .map((e) => FoodSize.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      addons: (json['addons'] as List? ?? const [])
          .map((e) => FoodAddon.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'restaurantId': restaurantId,
        'name': name,
        'description': description,
        'basePrice': basePrice,
        'imageUrl': imageUrl,
        'category': category,
        'isVeg': isVeg,
        'isPopular': isPopular,
        'rating': rating,
        'sizes': sizes.map((e) => e.toJson()).toList(),
        'addons': addons.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [
        id,
        restaurantId,
        name,
        description,
        basePrice,
        imageUrl,
        category,
        isVeg,
        isPopular,
        rating,
        sizes,
        addons,
      ];
}