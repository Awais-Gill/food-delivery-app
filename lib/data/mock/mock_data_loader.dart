import 'dart:convert';
import 'dart:core';
import 'package:flutter/services.dart';
import '../models/food.dart';
import '../models/restaurant.dart';

class MockDataset {
  final List<String> categories;
  final List promos;
  final List<Restaurant> restaurants;
  final List<Food> foods;

  const MockDataset({
    required this.categories,
    required this.promos,
    required this.restaurants,
    required this.foods,
  });
}

class MockDataLoader {
  MockDataLoader._();
  static MockDataset? _cache;

  static Future<MockDataset> load({
    String assetPath = 'assets/mock/mock_data.json',
    bool forceReload = false,
  }) async {
    if (_cache != null && !forceReload) return _cache!;

    final rawString = await rootBundle.loadString(assetPath);
    final Map<String, dynamic> jsonMap =
        json.decode(rawString) as Map<String, dynamic>;

    _cache = MockDataset(
      categories: List<String>.from(jsonMap['categories'] as List),
      promos: List.from(jsonMap['promos'] as List),
      restaurants: (jsonMap['restaurants'] as List)
          .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
          .toList(),
      foods: (jsonMap['foods'] as List)
          .map((e) => Food.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

    return _cache!;
  }
}