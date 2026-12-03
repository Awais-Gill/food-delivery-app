import 'package:equatable/equatable.dart';
import 'package:food_delivery_app/data/models/user_model.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

// 1. ThemeCubit (Hydrated)
class ThemeCubit extends HydratedCubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void toggle() {
    emit(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  ThemeMode? fromJson(Map<String, dynamic> json) {
    final index = json['themeMode'] as int?;
    return index != null ? ThemeMode.values[index] : ThemeMode.system;
  }

  @override
  Map<String, dynamic>? toJson(ThemeMode state) => {'themeMode': state.index};
}

// 2. OnboardingCubit (Hydrated)
class OnboardingState extends Equatable {
  final int pageIndex;
  final bool completed;

  const OnboardingState({this.pageIndex = 0, this.completed = false});

  OnboardingState copyWith({int? pageIndex, bool? completed}) => OnboardingState(
        pageIndex: pageIndex ?? this.pageIndex,
        completed: completed ?? this.completed,
      );

  @override
  List<Object?> get props => [pageIndex, completed];
}

class OnboardingCubit extends HydratedCubit<OnboardingState> {
  static const int totalPages = 3;

  OnboardingCubit() : super(const OnboardingState());

  void setPage(int index) => emit(state.copyWith(pageIndex: index));

  void next() {
    if (state.pageIndex + 1 >= totalPages) {
      skip();
    } else {
      emit(state.copyWith(pageIndex: state.pageIndex + 1));
    }
  }

  void skip() => emit(state.copyWith(completed: true));

  @override
  OnboardingState? fromJson(Map<String, dynamic> json) => OnboardingState(
        pageIndex: 0,
        completed: json['completed'] as bool? ?? false,
      );

  @override
  Map<String, dynamic>? toJson(OnboardingState state) =>
      {'completed': state.completed};
}

// 3. Role-Based AuthState & AuthCubit via UserModel (Hydrated)
enum UserRole {
  customer,
  admin,
}

class AuthState extends Equatable {
  final UserModel? user;

  const AuthState({this.user});

  bool get isLoggedIn => user != null;
  UserRole get role => user?.role ?? UserRole.customer;
  bool get isAdmin => isLoggedIn && user?.role == UserRole.admin;
  bool get isCustomer => isLoggedIn && user?.role == UserRole.customer;

  AuthState copyWith({UserModel? user}) => AuthState(user: user ?? this.user);

  @override
  List<Object?> get props => [user];
}

class AuthCubit extends HydratedCubit<AuthState> {
  AuthCubit() : super(const AuthState());

  void login(UserModel user, {required UserRole role}) => emit(AuthState(user: user));

  void logout() => emit(const AuthState());

  @override
  AuthState? fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    if (userJson == null) return const AuthState();
    return AuthState(user: UserModel.fromJson(userJson));
  }

  @override
  Map<String, dynamic>? toJson(AuthState state) => {
        'user': state.user?.toJson(),
      };
}