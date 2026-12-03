import 'package:equatable/equatable.dart';

class FoodOption extends Equatable {
  final String id;
  final String name;
  final double priceDelta;

  const FoodOption({
    required this.id,
    required this.name,
    this.priceDelta = 0.0,
  });

  factory FoodOption.fromJson(Map<String, dynamic> json) {
    return FoodOption(
      id: json['id'] as String,
      name: json['name'] as String,
      priceDelta: (json['priceDelta'] as num?)?.toDouble() ?? 0.0,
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

class Food extends Equatable {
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
  final List<FoodOption> sizes;
  final List<FoodOption> addons;

  const Food({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.basePrice,
    required this.imageUrl,
    required this.category,
    this.isVeg = false,
    this.isPopular = false,
    this.rating = 4.5,
    this.sizes = const [],
    this.addons = const [],
  });

  Food copyWith({
    String? id,
    String? restaurantId,
    String? name,
    String? description,
    double? basePrice,
    String? imageUrl,
    String? category,
    bool? isVeg,
    bool? isPopular,
    double? rating,
    List<FoodOption>? sizes,
    List<FoodOption>? addons,
  }) {
    return Food(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      name: name ?? this.name,
      description: description ?? this.description,
      basePrice: basePrice ?? this.basePrice,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      isVeg: isVeg ?? this.isVeg,
      isPopular: isPopular ?? this.isPopular,
      rating: rating ?? this.rating,
      sizes: sizes ?? this.sizes,
      addons: addons ?? this.addons,
    );
  }

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      basePrice: (json['basePrice'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      category: json['category'] as String,
      isVeg: json['isVeg'] as bool? ?? false,
      isPopular: json['isPopular'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      sizes:
          (json['sizes'] as List<dynamic>?)
              ?.map((e) => FoodOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      addons:
          (json['addons'] as List<dynamic>?)
              ?.map((e) => FoodOption.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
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
