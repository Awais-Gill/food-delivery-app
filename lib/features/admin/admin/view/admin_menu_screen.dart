import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/data/models/food.dart';
import 'package:food_delivery_app/data/repositories/catalog_repository.dart';
import 'package:food_delivery_app/features/admin/widgets/admin_drawer.dart';
import 'package:material_ui/material_ui.dart';

class AdminMenuScreen extends StatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  State<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends State<AdminMenuScreen> {
  final CatalogRepository _repository = const CatalogRepository();
  late Future<CatalogData> _catalogFuture;

  final List<Food> _customFoods = [];
  final Map<String, bool> _availability = {};

  @override
  void initState() {
    super.initState();
    _catalogFuture = _repository.getHomeCatalog();
  }

  Future<void> _openAddFoodSheet(
    BuildContext context,
    List<String> categories,
  ) async {
    final strings = AppStrings.of(context);
    final isGerman = strings.isGerman;

    final availableCategories = categories.isNotEmpty
        ? categories
        : ['Burger', 'Pizza', 'Wraps', 'Drinks'];

    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final imageUrlController = TextEditingController(
      text: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
    );

    String selectedCategory = availableCategories.first;
    bool isVeg = false;
    bool isPopular = false;
    final formKey = GlobalKey<FormState>();

    final Food? createdFood = await showModalBottomSheet<Food>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (innerContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(innerContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isGerman ? 'Neues Gericht hinzufügen' : 'Add New Food Item',
                        style: Theme.of(innerContext)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: isGerman ? 'Gerichtname' : 'Food Name',
                          prefixIcon: const Icon(Icons.fastfood_outlined),
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return strings.fieldRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: isGerman ? 'Beschreibung' : 'Description',
                          prefixIcon: const Icon(Icons.description_outlined),
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return strings.fieldRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        decoration: InputDecoration(
                          labelText: isGerman ? 'Kategorie' : 'Category',
                          prefixIcon: const Icon(Icons.category_outlined),
                        ),
                        items: availableCategories
                            .map(
                              (cat) => DropdownMenuItem<String>(
                                value: cat,
                                child: Text(cat),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => selectedCategory = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: isGerman ? 'Preis (€)' : 'Price (€)',
                          prefixIcon: const Icon(Icons.euro_rounded),
                        ),
                        validator: (value) {
                          final normalized =
                              (value ?? '').trim().replaceAll(',', '.');
                          final parsed = double.tryParse(normalized);
                          if (parsed == null || parsed <= 0) {
                            return isGerman
                                ? 'Gültigen Preis eingeben'
                                : 'Enter a valid price';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: imageUrlController,
                        decoration: InputDecoration(
                          labelText: isGerman ? 'Bild-URL' : 'Image URL',
                          prefixIcon: const Icon(Icons.image_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          isGerman ? 'Vegetarisch (Veg)' : 'Vegetarian (Veg)',
                        ),
                        value: isVeg,
                        onChanged: (val) => setSheetState(() => isVeg = val),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          isGerman ? 'Beliebt (Popular)' : 'Popular Item',
                        ),
                        value: isPopular,
                        onChanged: (val) =>
                            setSheetState(() => isPopular = val),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;

                          final normalizedPrice = priceController.text
                              .trim()
                              .replaceAll(',', '.');
                          final price = double.parse(normalizedPrice);
                          final imgUrl = imageUrlController.text.trim().isEmpty
                              ? 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800'
                              : imageUrlController.text.trim();

                          final newFood = Food(
                            id: 'food_${DateTime.now().millisecondsSinceEpoch}',
                            restaurantId: 'rest_1',
                            name: nameController.text.trim(),
                            description: descriptionController.text.trim(),
                            basePrice: price,
                            imageUrl: imgUrl,
                            category: selectedCategory,
                            isVeg: isVeg,
                            isPopular: isPopular,
                            rating: 4.5,
                            sizes: const [],
                            addons: const [],
                          );

                          Navigator.of(sheetContext).pop(newFood);
                        },
                        icon: const Icon(Icons.add),
                        label: Text(
                          isGerman ? 'Gericht speichern' : 'Save Food Item',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    imageUrlController.dispose();

    if (createdFood != null && mounted) {
      setState(() {
        _customFoods.insert(0, createdFood);
        _availability[createdFood.id] = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isGerman
                ? '${createdFood.name} hinzugefügt'
                : '${createdFood.name} added to menu',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isGerman = strings.isGerman;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return FutureBuilder<CatalogData>(
      future: _catalogFuture,
      builder: (context, snapshot) {
        final categories = snapshot.data?.categories ?? const <String>[];

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.manageMenu),
            actions: [
              IconButton(
                tooltip: isGerman ? 'Gericht hinzufügen' : 'Add Food Item',
                onPressed: () => _openAddFoodSheet(context, categories),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          drawer: const AdminDrawer(),
          body: _buildBody(context, snapshot, textTheme, colorScheme, isGerman),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncSnapshot<CatalogData> snapshot,
    TextTheme textTheme,
    ColorScheme colorScheme,
    bool isGerman,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting &&
        _customFoods.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError && _customFoods.isEmpty) {
      return Center(
        child: Text(
          isGerman
              ? 'Menü konnte nicht geladen werden'
              : 'Failed to load menu items',
        ),
      );
    }

    final List<Food> foods = [
      ..._customFoods,
      ...?snapshot.data?.allFoods,
    ];

    if (foods.isEmpty) {
      return Center(
        child: Text(
          isGerman ? 'Keine Gerichte verfügbar' : 'No menu items found',
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: foods.length,
      itemBuilder: (context, index) {
        final food = foods[index];
        final isAvailable = _availability[food.id] ?? true;

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: SwitchListTile(
            value: isAvailable,
            onChanged: (val) {
              setState(() => _availability[food.id] = val);
            },
            title: Text(
              food.name,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${food.category} • €${food.basePrice.toStringAsFixed(2)}${food.isVeg ? ' • Veg' : ''}',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    );
  }
}