import 'package:food_delivery_app/features/cart/bloc/cart_bloc.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_state.dart';
import 'package:food_delivery_app/features/navigation/view/app_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_strings.dart';
import '../../../data/models/food.dart';
import '../../../data/models/restaurant.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(strings.homeTitle),
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.favorite_border),
          //   onPressed: () => context.push('/favorites'),
          // ),
          BlocBuilder<CartBloc, CartState>(
            builder: (context, cartState) {
              final count = cartState.totalItemCount;
              return IconButton(
                onPressed: () => context.push('/cart'),
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.loading ||
              state.status == HomeStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == HomeStatus.failure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage ??
                          (strings.isGerman
                              ? 'Daten konnten nicht geladen werden.'
                              : 'Could not load data.'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () =>
                          context.read<HomeBloc>().add(const LoadHome()),
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        strings.isGerman ? 'Erneut versuchen' : 'Retry',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async =>
                context.read<HomeBloc>().add(const LoadHome()),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                // 1. Search Bar -> navigates to /search
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push('/search'),
                    child: IgnorePointer(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: strings.searchHint,
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. Category Chips
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      final isSelected = category == state.selectedCategory;
                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (_) => context.read<HomeBloc>().add(
                          SelectCategory(category),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Promo Carousel
                if (state.promos.isNotEmpty) ...[
                  SizedBox(
                    height: 136,
                    child: PageView.builder(
                      controller: PageController(viewportFraction: 0.9),
                      itemCount: state.promos.length,
                      itemBuilder: (context, index) {
                        final promo = state.promos[index];
                        return _PromoBannerCard(promo: promo);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // 4. Popular Items
                _SectionHeader(title: strings.popularNow),
                const SizedBox(height: 10),
                BlocSelector<HomeBloc, HomeState, List<Food>>(
                  selector: (s) => s.filteredPopularFoods,
                  builder: (context, foods) {
                    if (foods.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          strings.isGerman
                              ? 'Keine beliebten Gerichte in dieser Kategorie.'
                              : 'No popular dishes in this category.',
                        ),
                      );
                    }
                    return SizedBox(
                      height: 196,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: foods.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) =>
                            _PopularFoodCard(food: foods[index]),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),

                // 5. Restaurants List
                _SectionHeader(title: strings.restaurants),
                const SizedBox(height: 10),
                BlocSelector<HomeBloc, HomeState, List<Restaurant>>(
                  selector: (s) => s.filteredRestaurants,
                  builder: (context, restaurants) {
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: restaurants.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _RestaurantCard(restaurant: restaurants[index]),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  final Map<String, dynamic> promo;
  const _PromoBannerCard({required this.promo});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(right: 10),
      color: colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              promo['title'] as String? ?? '',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              promo['subtitle'] as String? ?? '',
              style: TextStyle(
                color: colorScheme.onPrimary.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularFoodCard extends StatelessWidget {
  final Food food;
  const _PopularFoodCard({required this.food});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 165,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/food/${food.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(
                food.imageUrl,
                height: 105,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 105,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.fastfood),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '€${food.basePrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  const _RestaurantCard({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/restaurant/${restaurant.id}'),
        child: Row(
          children: [
            Image.network(
              restaurant.imageUrl,
              width: 104,
              height: 104,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 104,
                height: 104,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.storefront),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      restaurant.cuisine,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 15, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text('${restaurant.rating}'),
                        const SizedBox(width: 12),
                        const Icon(Icons.schedule, size: 15),
                        const SizedBox(width: 4),
                        Text(restaurant.deliveryTime),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
