import 'package:material_ui/material_ui.dart';

// Shared styles
import 'package:food_delivery/core/constants/app_sizes.dart';
import 'package:food_delivery/constants/app_colors.dart';
import 'package:food_delivery/constants/app_text_styles.dart';

import '../menu_item.dart';

class MenuItemFormScreen extends StatefulWidget {
  const MenuItemFormScreen({super.key, this.item});

  /// null means a new item.
  final MenuItem? item;

  @override
  State<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}

class _MenuItemFormScreenState extends State<MenuItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _description =
      TextEditingController(text: widget.item?.description);
  late final _price =
      TextEditingController(text: widget.item?.price.toStringAsFixed(2));
  late String _category = widget.item?.category ?? menuCategories.first;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      MenuItem(
        id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        description: _description.text.trim(),
        price: double.parse(_price.text.trim()),
        category: _category,
        imagePath: widget.item?.imagePath ?? '',
        isAvailable: widget.item?.isAvailable ?? true,
        highlight: widget.item?.highlight ?? '',
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.inputRadius),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSizes.paddingMedium);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          widget.item == null ? 'Add Food' : 'Edit Food',
          style: AppTextStyles.titleLarge,
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image placeholder (picking a photo needs a package)
              Container(
                height: AppSizes.logoSize,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                child: const Icon(Icons.add_a_photo_outlined,
                    size: AppSizes.iconLarge, color: AppColors.primary),
              ),
              gap,
              TextFormField(
                controller: _name,
                decoration: _decoration('Food name'),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Enter the food name'
                    : null,
              ),
              gap,
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: _decoration('Category'),
                items: [
                  for (final category in menuCategories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) => _category = value ?? _category,
              ),
              gap,
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: _decoration('Description'),
              ),
              gap,
              TextFormField(
                controller: _price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoration('Price (\$)'),
                validator: (value) {
                  final price = double.tryParse((value ?? '').trim());
                  return price == null || price <= 0
                      ? 'Enter a valid price'
                      : null;
                },
              ),
              const SizedBox(height: AppSizes.paddingLarge),
              SizedBox(
                height: AppSizes.buttonHeight,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}