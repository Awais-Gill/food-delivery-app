import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../data/models/food.dart';

class MenuState extends Equatable {
  final List<Food> customFoods;
  final Map<String, bool> availability;

  const MenuState({
    this.customFoods = const [],
    this.availability = const {},
  });

  bool isAvailable(String foodId) => availability[foodId] ?? true;

  MenuState copyWith({
    List<Food>? customFoods,
    Map<String, bool>? availability,
  }) {
    return MenuState(
      customFoods: customFoods ?? this.customFoods,
      availability: availability ?? this.availability,
    );
  }

  Map<String, dynamic> toJson() => {
        'customFoods': customFoods.map((f) => f.toJson()).toList(),
        'availability': availability,
      };

  factory MenuState.fromJson(Map<String, dynamic> json) {
    final rawAvail = json['availability'] as Map<String, dynamic>? ?? {};
    return MenuState(
      customFoods: (json['customFoods'] as List<dynamic>? ?? [])
          .map((e) => Food.fromJson(e as Map<String, dynamic>))
          .toList(),
      availability: rawAvail.map((k, v) => MapEntry(k, v as bool)),
    );
  }

  @override
  List<Object?> get props => [customFoods, availability];
}

class MenuCubit extends HydratedCubit<MenuState> {
  MenuCubit() : super(const MenuState());

  void addFood(Food food) {
    final updatedAvailability = Map<String, bool>.from(state.availability)
      ..[food.id] = true;
    emit(
      state.copyWith(
        customFoods: [food, ...state.customFoods],
        availability: updatedAvailability,
      ),
    );
  }

  void toggleAvailability(String foodId, bool isAvailable) {
    final updatedAvailability = Map<String, bool>.from(state.availability)
      ..[foodId] = isAvailable;
    emit(state.copyWith(availability: updatedAvailability));
  }

  @override
  MenuState? fromJson(Map<String, dynamic> json) {
    try {
      return MenuState.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(MenuState state) => state.toJson();
}