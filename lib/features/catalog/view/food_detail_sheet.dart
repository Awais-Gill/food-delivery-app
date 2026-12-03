import 'package:food_delivery_app/features/cart/widgets/cart_helper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';

class FoodDetailSheet extends StatefulWidget {
  final Restaurant restaurant;
  final Food food;

  const FoodDetailSheet({
    super.key,
    required this.restaurant,
    required this.food,
  });

  @override
  State<FoodDetailSheet> createState() => _FoodDetailSheetState();
}

class _FoodDetailSheetState extends State<FoodDetailSheet> {
  late FoodOption? _selectedSize;
  final Set<String> _selectedAddonIds = <String>{};
  final TextEditingController _noteController = TextEditingController();
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedSize =
        widget.food.sizes.isNotEmpty ? widget.food.sizes.first : null;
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
    SnackBar(
      content: Text('${widget.food.name} x$_quantity added to cart'),
    ),
  );
  Navigator.of(context).pop();
}

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final food = widget.food;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  food.imageUrl,
                  height: 165,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 165,
                    color: colorScheme.surfaceContainerHighest,
                    alignment: Alignment.center,
                    child: const Icon(Icons.fastfood, size: 36),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      food.name,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '€${_unitPrice.toStringAsFixed(2)}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                food.description,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (food.sizes.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'Choose Size',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: food.sizes.map((size) {
                    final selected = _selectedSize?.id == size.id;
                    final deltaText = size.priceDelta > 0
                        ? ' (+€${size.priceDelta.toStringAsFixed(2)})'
                        : '';
                    return ChoiceChip(
                      label: Text('${size.name}$deltaText'),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedSize = size),
                    );
                  }).toList(),
                ),
              ],
              if (food.addons.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'Add-ons',
                  style: textTheme.titleSmall?.copyWith(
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
                    subtitle: Text('+€${addon.priceDelta.toStringAsFixed(2)}'),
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
              const SizedBox(height: 12),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Special instructions (optional)',
                  hintText: 'e.g. No onions, extra napkins',
                ),
              ),
              const SizedBox(height: 18),
              Row(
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
                      child: Text('Add • €${_totalPrice.toStringAsFixed(2)}'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}