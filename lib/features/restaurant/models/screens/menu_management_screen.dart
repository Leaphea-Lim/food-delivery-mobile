import 'package:material_ui/material_ui.dart';

// Shared styles
import 'package:food_delivery/core/constants/app_sizes.dart';
import 'package:food_delivery/constants/app_colors.dart';
import 'package:food_delivery/constants/app_text_styles.dart';

import '../menu_item.dart';
import 'menu_item_form_screen.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  final List<MenuItem> _items = List.of(demoMenuItems);
  String _category = 'All';
  String _query = '';

  Future<void> _openForm([MenuItem? item]) async {
    final result = await Navigator.push<MenuItem>(
      context,
      MaterialPageRoute(builder: (_) => MenuItemFormScreen(item: item)),
    );
    if (result == null || !mounted) return;
    setState(() {
      final index = _items.indexWhere((e) => e.id == result.id);
      if (index == -1) {
        _items.add(result);
      } else {
        _items[index] = result;
      }
    });
  }

  void _setAvailable(String id, bool value) {
    setState(() {
      final index = _items.indexWhere((e) => e.id == id);
      _items[index] = _items[index].copyWith(isAvailable: value);
    });
  }

  Future<void> _delete(MenuItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _items.removeWhere((e) => e.id == item.id));
  }

  @override
  Widget build(BuildContext context) {
    final visible = _items
        .where((item) =>
            (_category == 'All' || item.category == _category) &&
            item.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          children: [
            // Header
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Menu', style: AppTextStyles.titleLarge),
                      Text('Manage your food items',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Notifications',
                  onPressed: () {},
                  icon: const Badge(
                    smallSize: AppSizes.paddingSmall,
                    child: Icon(Icons.notifications_none),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingSmall),
                  ),
                  onPressed: _openForm,
                  icon: const Icon(Icons.add, size: AppSizes.iconSmall),
                  label: const Text('Add Food'),
                ),
                const SizedBox(width: AppSizes.paddingSmall),
                const CircleAvatar(
                  radius: AppSizes.paddingMedium,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person_outline,
                      size: AppSizes.iconSmall, color: AppColors.textWhite),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search food items...',
                filled: true,
                fillColor: AppColors.cardBackground,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: const Icon(Icons.tune),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.inputRadius),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final category in ['All', ...menuCategories])
                    Padding(
                      padding: const EdgeInsets.only(
                          right: AppSizes.paddingSmall),
                      child: ChoiceChip(
                        label: Text(category == 'All'
                            ? 'All (${_items.length})'
                            : category),
                        labelStyle: AppTextStyles.caption.copyWith(
                          color: _category == category
                              ? AppColors.textWhite
                              : AppColors.textSecondary,
                        ),
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.cardBackground,
                        selected: _category == category,
                        onSelected: (_) =>
                            setState(() => _category = category),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            Text(
              'Showing ${visible.length} items • ${menuCategories.length} categories',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            if (visible.isEmpty)
              const Center(
                child:
                    Text('No food items found', style: AppTextStyles.subtitle),
              ),
            for (final item in visible) ...[
              _MenuItemCard(
                item: item,
                onAvailable: (value) => _setAvailable(item.id, value),
                onEdit: () => _openForm(item),
                onDelete: () => _delete(item),
              ),
              const SizedBox(height: AppSizes.paddingSmall),
            ],
          ],
        ),
      ),
      // TODO: use the team's shared bottom bar if there is one
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'Sales'),
          BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined), label: 'Profile'),
        ],
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  const _MenuItemCard({
    required this.item,
    required this.onAvailable,
    required this.onEdit,
    required this.onDelete,
  });

  final MenuItem item;
  final ValueChanged<bool> onAvailable;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    const imageSize = AppSizes.paddingXLarge * 2.5;
    const placeholder = ColoredBox(
      color: AppColors.primaryLight,
      child: Icon(Icons.fastfood_outlined, color: AppColors.primary),
    );

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingSmall),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipOval(
                    child: SizedBox.square(
                      dimension: imageSize,
                      child: item.imagePath.isEmpty
                          ? placeholder
                          : Image.asset(
                              item.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => placeholder,
                            ),
                    ),
                  ),
                  _Pill(item.category, AppColors.textPrimary,
                      AppColors.cardBackground),
                ],
              ),
              const SizedBox(width: AppSizes.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: AppTextStyles.titleMedium),
                    if (item.highlight.isNotEmpty)
                      Text(item.highlight, style: AppTextStyles.caption),
                    const SizedBox(height: AppSizes.paddingSmall),
                    Text('\$${item.price.toStringAsFixed(2)}',
                        style: AppTextStyles.titleMedium),
                  ],
                ),
              ),
              _Pill(
                item.isAvailable ? '• Available' : '• Sold out',
                item.isAvailable ? AppColors.primary : AppColors.error,
                item.isAvailable
                    ? AppColors.primaryLight
                    : AppColors.statusCancelledBg,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingSmall),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppSizes.paddingLarge),
            ),
            child: Row(
              children: [
                Switch(
                  value: item.isAvailable,
                  activeTrackColor: AppColors.primary,
                  onChanged: onAvailable,
                ),
                const SizedBox(width: AppSizes.paddingSmall),
                Expanded(
                  child: Text(
                    item.isAvailable ? 'Live on Menu' : 'Out of stock',
                    style: AppTextStyles.caption,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.error),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.color, this.background);

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSmall,
        vertical: AppSizes.paddingTiny,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.badgeRadius),
      ),
      child: Text(text, style: AppTextStyles.badge.copyWith(color: color)),
    );
  }
}