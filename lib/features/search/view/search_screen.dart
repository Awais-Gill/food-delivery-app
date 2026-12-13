import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:food_delivery_app/data/repositories/catalog_repository.dart';
import 'package:food_delivery_app/features/search/cubit/search_cubit.dart';
import 'package:food_delivery_app/features/search/view/search_widgets.dart';

/// Replaces the `/search` placeholder in router.dart:
///   GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final Future<CatalogData> _catalogFuture =
      const CatalogRepository().getHomeCatalog();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: FutureBuilder<CatalogData>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Could not load data.'));
          }

          final data = snapshot.data!;
          return BlocProvider(
            create: (_) => SearchCubit(
              restaurants: data.restaurants,
              foods: data.allFoods,
            ),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: SearchField(),
                ),
                Expanded(
                  child: BlocBuilder<SearchCubit, SearchState>(
                    builder: (context, state) {
                      if (!state.hasQuery) {
                        return Center(
                          child: Text(
                            'Search restaurants, cuisines or dishes',
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                        );
                      }
                      return const SearchResultsView();
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}