import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/shared_widgets.dart';
import '../../models/food_mock_data.dart';
import '../../models/menu_item_model.dart';
import '../../models/restaurant_model.dart';
import 'restaurant_images.dart';

/// Static customer restaurant menu screen using the lead-approved mock data.
class RestaurantMenuScreen extends StatefulWidget {
  final RestaurantModel restaurant;
  final String? imageUrl;

  const RestaurantMenuScreen({
    super.key,
    required this.restaurant,
    this.imageUrl,
  });

  @override
  State<RestaurantMenuScreen> createState() => _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen> {
  String _selectedCategory = 'All';
  bool _isFavorite = false;

  List<MenuItemModel> get _restaurantMenu => FoodMockData.menuItems
      .where((item) => item.restaurantId == widget.restaurant.id)
      .toList();

  List<String> get _categories => <String>[
        'All',
        ..._restaurantMenu.map((item) => item.category).toSet(),
      ];

  List<MenuItemModel> get _visibleMenu {
    if (_selectedCategory == 'All') return _restaurantMenu;

    return _restaurantMenu
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  String get _restaurantImage =>
      widget.imageUrl ?? restaurantImageFor(widget.restaurant);

  String _foodImage(MenuItemModel item) {
    if (item.imageUrl != null) return item.imageUrl!;

    final searchableText = '${item.name} ${item.category}'.toLowerCase();
    if (searchableText.contains('coffee') ||
        searchableText.contains('drink')) {
      return restaurantImageById['rest_04']!;
    }
    if (searchableText.contains('noodle')) {
      return restaurantImageById['rest_03']!;
    }
    if (searchableText.contains('beef') ||
        searchableText.contains('grill')) {
      return restaurantImageById['rest_02']!;
    }

    return restaurantImageById[item.restaurantId] ?? _restaurantImage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeroHeader()),
            SliverToBoxAdapter(
              child: _CategorySelector(
                categories: _categories,
                selectedCategory: _selectedCategory,
                onCategorySelected: (category) {
                  setState(() => _selectedCategory = category);
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingMedium,
                AppSizes.paddingLarge,
                AppSizes.paddingMedium,
                AppSizes.paddingSmall,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Popular menu', style: AppTextStyles.titleLarge),
                    Text(
                      '${_visibleMenu.length} items',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ),
            if (_visibleMenu.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateView(
                  icon: Icons.restaurant_menu_outlined,
                  title: 'No menu items yet',
                  description: 'This restaurant has no items in this category.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingMedium,
                  AppSizes.paddingSmall,
                  AppSizes.paddingMedium,
                  AppSizes.paddingXLarge,
                ),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = _visibleMenu[index];
                      return _MenuItemCard(
                        item: item,
                        imageUrl: _foodImage(item),
                        onAdd: item.isAvailable
                            ? () => _showAddedMessage(item)
                            : null,
                      );
                    },
                    childCount: _visibleMenu.length,
                  ),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSizes.paddingMedium,
                    mainAxisSpacing: AppSizes.paddingMedium,
                    mainAxisExtent: 276,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    return SizedBox(
      height: 366,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 278,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _restaurantImage,
                    fit: BoxFit.cover,
                    cacheWidth: 900,
                    cacheHeight: 556,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.primaryLight,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.restaurant,
                        color: AppColors.primary,
                        size: 64,
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x66000000),
                          Colors.transparent,
                          Color(0x44000000),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: AppSizes.paddingMedium,
            left: AppSizes.paddingMedium,
            child: _HeroActionButton(
              icon: Icons.arrow_back_rounded,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            top: AppSizes.paddingMedium,
            right: AppSizes.paddingMedium,
            child: _HeroActionButton(
              icon: _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              iconColor: _isFavorite ? AppColors.error : AppColors.textPrimary,
              onPressed: () => setState(() => _isFavorite = !_isFavorite),
            ),
          ),
          Positioned(
            left: AppSizes.paddingMedium,
            right: AppSizes.paddingMedium,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.paddingMedium,
                AppSizes.paddingMedium,
                AppSizes.paddingMedium,
                AppSizes.paddingSmall,
              ),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.restaurant.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(fontSize: 20),
                        ),
                      ),
                      _OpenStatus(isOpen: widget.restaurant.isOpen),
                    ],
                  ),
                  if (widget.restaurant.nameKhmer != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.restaurant.nameKhmer!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                  const SizedBox(height: AppSizes.paddingTiny),
                  Text(widget.restaurant.cuisine, style: AppTextStyles.subtitle),
                  const SizedBox(height: AppSizes.paddingSmall),
                  Wrap(
                    spacing: AppSizes.paddingMedium,
                    runSpacing: AppSizes.paddingTiny,
                    children: [
                      _InfoText(
                        icon: Icons.star_rounded,
                        text:
                            '${widget.restaurant.rating.toStringAsFixed(1)} (${widget.restaurant.reviewCount})',
                        color: AppColors.warning,
                      ),
                      _InfoText(
                        icon: Icons.schedule_rounded,
                        text: '${widget.restaurant.deliveryTimeMinutes} min',
                      ),
                      _InfoText(
                        icon: Icons.delivery_dining,
                        text: Formatters.formatCurrency(
                          widget.restaurant.deliveryFee,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingSmall),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primary,
                        size: AppSizes.iconSmall,
                      ),
                      const SizedBox(width: AppSizes.paddingTiny),
                      Expanded(
                        child: Text(
                          widget.restaurant.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddedMessage(MenuItemModel item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} added to cart.'),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onPressed;

  const _HeroActionButton({
    required this.icon,
    this.iconColor = AppColors.textPrimary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: 'Action',
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor),
      ),
    );
  }
}

class _OpenStatus extends StatelessWidget {
  final bool isOpen;

  const _OpenStatus({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSmall,
        vertical: AppSizes.paddingTiny,
      ),
      decoration: BoxDecoration(
        color: isOpen ? AppColors.secondaryLight : AppColors.statusCancelledBg,
        borderRadius: BorderRadius.circular(AppSizes.badgeRadius),
      ),
      child: Text(
        isOpen ? 'Open' : 'Closed',
        style: AppTextStyles.badge.copyWith(
          color: isOpen ? AppColors.secondaryHover : AppColors.error,
        ),
      ),
    );
  }
}

class _InfoText extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoText({
    required this.icon,
    required this.text,
    this.color = AppColors.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.iconSmall, color: color),
        const SizedBox(width: AppSizes.paddingTiny),
        Text(text, style: AppTextStyles.caption),
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const _CategorySelector({
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.paddingMedium,
          AppSizes.paddingSmall,
          AppSizes.paddingMedium,
          0,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: AppSizes.paddingSmall),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;

          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (_) => onCategorySelected(category),
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.cardBackground,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            labelStyle: AppTextStyles.body.copyWith(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}

class _MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final String imageUrl;
  final VoidCallback? onAdd;

  const _MenuItemCard({
    required this.item,
    required this.imageUrl,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: item.isAvailable ? 1 : 0.55,
      child: Material(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 126,
                width: double.infinity,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  cacheWidth: 360,
                  cacheHeight: 252,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.primaryLight,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.fastfood_outlined,
                      color: AppColors.primary,
                      size: AppSizes.iconLarge,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingSmall),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: AppSizes.paddingTiny),
                      Text(
                        item.category,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingTiny),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Formatters.formatCurrency(item.price),
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (onAdd != null)
                            InkWell(
                              onTap: onAdd,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: AppSizes.iconSmall,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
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
