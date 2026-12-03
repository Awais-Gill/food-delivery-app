import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/catalog_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final CatalogRepository repository;

  HomeBloc({required this.repository}) : super(const HomeState()) {
    on<LoadHome>(_onLoadHome);
    on<SelectCategory>(_onSelectCategory);
  }

  Future<void> _onLoadHome(LoadHome event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));
    try {
      final data = await repository.getHomeCatalog();
      emit(
        state.copyWith(
          status: HomeStatus.success,
          categories: data.categories,
          promos: data.promos,
          popularFoods: data.popularFoods,
          restaurants: data.restaurants,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onSelectCategory(SelectCategory event, Emitter<HomeState> emit) {
    emit(state.copyWith(selectedCategory: event.category));
  }
}