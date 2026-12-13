import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:food_delivery_app/features/search/cubit/search_cubit.dart';

class SearchField extends StatefulWidget {
  const SearchField({super.key});

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onChanged: (value) {
        context.read<SearchCubit>().onQueryChanged(value);
        setState(() {}); // refresh the clear button
      },
      decoration: InputDecoration(
        hintText: 'Search restaurants or dishes',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  context.read<SearchCubit>().clear();
                  setState(() {});
                },
              ),
      ),
    );
  }
}

/// Put this inside an Expanded (or any bounded-height parent).
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        if (state.isSearching && !state.hasResults) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!state.hasResults) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off, size: 56, color: colorScheme.outline),
                  const SizedBox(height: 12),
                  Text(
                    'No results for "${state.query.trim()}"',
                    style: textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Try a restaurant name, a cuisine or a dish.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        final cubit = context.read<SearchCubit>();

        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            if (state.restaurants.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text('Restaurants', style: textTheme.titleSmall),
              ),
              ...state.restaurants.map(
                (r) => ListTile(
                  leading: const Icon(Icons.storefront),
                  title: Text(r.name),
                  subtitle: Text(r.cuisine),
                  onTap: () => context.push('/restaurant/${r.id}'),
                ),
              ),
            ],
            if (state.foods.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text('Dishes', style: textTheme.titleSmall),
              ),
              ...state.foods.map(
                (f) => ListTile(
                  leading: const Icon(Icons.restaurant_menu),
                  title: Text(f.name),
                  subtitle: Text(cubit.restaurantNameFor(f.restaurantId)),
                  trailing: Text('€${f.basePrice.toStringAsFixed(2)}'),
                  onTap: () => context.push('/restaurant/${f.restaurantId}'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}