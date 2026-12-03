import 'package:food_delivery_app/features/cart/bloc/cart_bloc.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_state.dart';
import 'package:food_delivery_app/features/cart/widgets/cart_helper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';
import 'package:food_delivery_app/features/catalog/bloc/food_detail_bloc.dart';

class FoodDetailScreen extends StatelessWidget {
  const FoodDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FoodDetailBloc, FoodDetailState>(
      builder: (context, state) {
        if (state.status == FoodDetailStatus.loading ||
            state.status == FoodDetailStatus.initial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.status == FoodDetailStatus.failure ||
            state.food == null ||
            state.restaurant == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(state.errorMessage ?? 'Food item not found'),
            ),
          );
        }

        return _FoodDetailContent(
          food: state.food!,
          restaurant: state.restaurant!,
        );
      },
    );
  }
}

class _FoodDetailContent extends StatefulWidget {
  final Food food;
  final Restaurant restaurant;

  const _FoodDetailContent({required this.food, required this.restaurant});

  @override
  State<_FoodDetailContent> createState() => _FoodDetailContentState();
}

class _FoodDetailContentState extends State<_FoodDetailContent> {
  late FoodOption? _selectedSize;
  final Set<String> _selectedAddonIds = <String>{};
  final TextEditingController _noteController = TextEditingController();
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.food.sizes.isNotEmpty
        ? widget.food.sizes.first
        : null;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _unitPrice {
    final sizeDelta = _selectedSize?.priceDelta ?? 0.0;
    final addonsDelta = widget.food.addons
        .where((a) => _selectedAddonIds.contains(a.id))
        .fold<double>(0.0, (sum, a) => sum + a.priceDelta);
    return widget.food.basePrice + sizeDelta + addonsDelta;
  }

  double get _totalPrice => _unitPrice * _quantity;

  Future<void> _onAddToCart() async {
    final selectedAddons = widget.food.addons
        .where((a) => _selectedAddonIds.contains(a.id))
        .toList();

    final added = await handleAddToCartWithConflictCheck(
      context: context,
      restaurant: widget.restaurant,
      food: widget.food,
      selectedSize: _selectedSize,
      selectedAddons: selectedAddons,
      quantity: _quantity,
    );

    if (!added || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.food.name} x$_quantity added to cart')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final food = widget.food;
    final restaurant = widget.restaurant;

    return Scaffold(
      appBar: AppBar(
        title: Text(food.name),
        actions: [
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 230,
              width: double.infinity,
              child: Image.network(
                food.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: colorScheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: const Icon(Icons.fastfood, size: 48),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (food.isPopular) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Popular Now',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: food.isVeg
                              ? colorScheme.secondaryContainer
                              : colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          food.isVeg ? 'Veg' : 'Non-Veg',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        food.rating.toStringAsFixed(1),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          food.name,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '€${_unitPrice.toStringAsFixed(2)}',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    food.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Restaurant Banner Card (Direct link to restaurant menu)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/restaurant/${restaurant.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                restaurant.imageUrl,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 48,
                                  height: 48,
                                  color: colorScheme.surfaceContainerHighest,
                                  child: const Icon(Icons.storefront),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    restaurant.name,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${restaurant.deliveryTime} • ${restaurant.deliveryFee == 0 ? 'Free delivery' : '€${restaurant.deliveryFee.toStringAsFixed(2)} delivery'}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (food.sizes.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Choose Size',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: food.sizes.map((size) {
                        final selected = _selectedSize?.id == size.id;
                        final delta = size.priceDelta > 0
                            ? ' (+€${size.priceDelta.toStringAsFixed(2)})'
                            : '';
                        return ChoiceChip(
                          label: Text('${size.name}$delta'),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _selectedSize = size),
                        );
                      }).toList(),
                    ),
                  ],

                  if (food.addons.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Add-ons',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...food.addons.map((addon) {
                      final checked = _selectedAddonIds.contains(addon.id);
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: checked,
                        title: Text(addon.name),
                        subtitle: Text(
                          '+€${addon.priceDelta.toStringAsFixed(2)}',
                        ),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedAddonIds.add(addon.id);
                            } else {
                              _selectedAddonIds.remove(addon.id);
                            }
                          });
                        },
                      );
                    }),
                  ],

                  const SizedBox(height: 16),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Special instructions (optional)',
                      hintText: 'e.g. Less spicy, extra sauce on side',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        '$_quantity',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _quantity++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _onAddToCart,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Add to Cart • €${_totalPrice.toStringAsFixed(2)}',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
