import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/shared_widgets.dart';
import '../../models/food_mock_data.dart';
import '../../models/menu_item_model.dart';
import '../../models/restaurant_model.dart';
import '../food/food_details_screen.dart';
import '../restaurant/restaurant_menu_screen.dart';

/// Customer search screen backed by local sample data until the API is ready.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _selectedFilter = 'All';
  String _selectedCuisine = 'All';

  static const _filters = ['All', 'Restaurants', 'Food'];
  static const _homeImagesByRestaurant = {
    'rest_01':
        'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=700',
    'rest_02':
        'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=700',
    'rest_03':
        'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=700',
    'rest_04':
        'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=700',
  };
  static const _cuisineImages = {
    'Breakfast': 'https://media.istockphoto.com/id/1697714941/photo/3d-rice-bag-with-scoop-icon.jpg?b=1&s=612x612&w=0&k=20&c=Uw5NR35Leq2hb92f31IYOBFHXUll2xIGnz68TyVtWRc=',
    'Lunch': 'https://media.istockphoto.com/id/2270714792/photo/asian-food-3d-icon-salad-bowl-lettuce-cucumber-tomato-vegetable-garnish-on-transparency.webp?a=1&b=1&s=612x612&w=0&k=20&c=tRPGuTbQ9lHinKKXf49Ryzk6di2uWMls4H_pcZjwIO0=',
    'Grill': 'https://media.istockphoto.com/id/1439387097/photo/3d-rendering-of-fried-chicken-fast-food-icon.jpg?b=1&s=612x612&w=0&k=20&c=pOm4ab_zR8tj_k8dhpDCT4JqdEDHikwQLSXHwsA6SqE=',
    'Noodles': 'https://media.istockphoto.com/id/1955726084/photo/3d-big-pizza-icon.jpg?b=1&s=612x612&w=0&k=20&c=4BjOx4b3nN1I9ohiC_bSeK5amyI0XRHDjZg7UW5wMOg=',
    'Coffee': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3s2MHgLK6MI3BUHe8sONhF2nnrWNex-b-sjNetSmA4w&s=10',
    'Drinks': 'https://media.istockphoto.com/id/543444782/photo/drink-can.jpg?b=1&s=612x612&w=0&k=20&c=8ZvGV-BVci7Di8riIk1_3UkpeZRRVBrg5qsSH4Pv580=',
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RestaurantModel> get _restaurants {
    final query = _query.trim().toLowerCase();
    return FoodMockData.restaurants.where((restaurant) {
      if (query.isEmpty) return true;
      final searchableText = [
        restaurant.name,
        restaurant.nameKhmer ?? '',
        restaurant.cuisine,
        restaurant.categories.join(' '),
      ].join(' ').toLowerCase();
      return searchableText.contains(query);
    }).toList();
  }

  List<MenuItemModel> get _foods {
    final query = _query.trim().toLowerCase();
    return FoodMockData.menuItems.where((food) {
      final matchesCuisine =
          _selectedCuisine == 'All' || food.category == _selectedCuisine;
      if (!matchesCuisine) return false;
      if (query.isEmpty) return true;
      final restaurantName = _restaurantName(food.restaurantId);
      final searchableText = [
        food.name,
        food.nameKhmer ?? '',
        food.description,
        food.category,
        food.options.join(' '),
        restaurantName,
      ].join(' ').toLowerCase();
      return searchableText.contains(query);
    }).toList();
  }

  String _restaurantName(String restaurantId) {
    return FoodMockData.restaurants
        .firstWhere(
          (restaurant) => restaurant.id == restaurantId,
          orElse: () => FoodMockData.restaurants.first,
        )
        .name;
  }

  List<String> get _cuisineCategories {
    return [
      'All',
      ...FoodMockData.menuItems.map((food) => food.category).toSet(),
    ];
  }

  RestaurantModel _restaurantForFood(MenuItemModel food) {
    return FoodMockData.restaurants.firstWhere(
      (restaurant) => restaurant.id == food.restaurantId,
      orElse: () => FoodMockData.restaurants.first,
    );
  }

  String _homeImageForFood(MenuItemModel food) {
    final searchableText = '${food.name} ${food.category}'.toLowerCase();
    if (searchableText.contains('coffee') || searchableText.contains('drink')) {
      return _homeImagesByRestaurant['rest_04'] ??
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=700';
    }
    if (searchableText.contains('noodle')) {
      return _homeImagesByRestaurant['rest_03'] ??
          'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=700';
    }
    if (searchableText.contains('beef') || searchableText.contains('grill')) {
      return _homeImagesByRestaurant['rest_02'] ??
          'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=700';
    }
    return _homeImagesByRestaurant[food.restaurantId] ??
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=700';
  }

  @override
  Widget build(BuildContext context) {
    final showRestaurants = _selectedFilter != 'Food';
    final showFoods = _selectedFilter != 'Restaurants';
    final hasResults =
        (showRestaurants && _restaurants.isNotEmpty) ||
        (showFoods && _foods.isNotEmpty);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              automaticallyImplyLeading: false,
              toolbarHeight: 80,
              titleSpacing: 0,
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              title: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingMedium,
                  vertical: AppSizes.paddingSmall,
                ),
                child: SearchInputField(
                  controller: _searchController,
                  hintText: 'Search food or restaurants...',
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildHeader()),
            if (hasResults)
              SliverToBoxAdapter(
                child: _buildResults(
                  showRestaurants: showRestaurants,
                  showFoods: showFoods,
                ),
              )
            else
              const SliverToBoxAdapter(
                child: SizedBox(
                  height: 360,
                  child: EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'No results found',
                    description:
                        'Try a different food, restaurant, or category.',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.paddingMedium,
        AppSizes.paddingMedium,
        AppSizes.paddingMedium,
        AppSizes.paddingMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCuisineSection(),
          const SizedBox(height: AppSizes.paddingMedium),
          Row(
            children: List.generate(_filters.length, (index) {
              final filter = _filters[index];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _filters.length - 1
                        ? 0
                        : AppSizes.paddingSmall,
                  ),
                  child: _buildFilterButton(filter),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String filter) {
    final selected = _selectedFilter == filter;

    return SizedBox(
      width: double.infinity,
      height: 38,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.inputRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.inputRadius),
          onTap: () {
            setState(() {
              _selectedFilter = filter;
              if (filter == 'All') _selectedCuisine = 'All';
            });
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.inputRadius),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Text(
              filter,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: selected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCuisineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your favorite cuisines', style: AppTextStyles.titleMedium),
        const SizedBox(height: AppSizes.paddingSmall),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _cuisineCategories.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: AppSizes.paddingSmall),
            itemBuilder: (context, index) {
              final cuisine = _cuisineCategories[index];
              final selected = _selectedCuisine == cuisine;
              final imageUrl = cuisine == 'All'
                  ? 'https://media.istockphoto.com/id/1309015786/photo/cheeseburger.jpg?b=1&s=612x612&w=0&k=20&c=kJoPupUSUqTh4pIpNOSv01v7RwnQKjeaAD0wPvII1ZE='
                  : _cuisineImages[cuisine];

              return SizedBox(
                width: 82,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSizes.inputRadius),
                  onTap: () {
                    setState(() {
                      _selectedCuisine = cuisine;
                      _selectedFilter = cuisine == 'All' ? 'All' : 'Food';
                    });
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primaryLight
                              : const Color(0xFFF5EDFF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: imageUrl == null
                                ? const Icon(
                                    Icons.restaurant_menu_rounded,
                                    color: AppColors.primary,
                                    size: AppSizes.iconLarge,
                                  )
                                : Image.network(
                                    imageUrl,
                                    cacheWidth: 128,
                                    cacheHeight: 128,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.restaurant_menu_rounded,
                                      color: AppColors.primary,
                                      size: AppSizes.iconLarge,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        cuisine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption.copyWith(
                          color: selected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResults({
    required bool showRestaurants,
    required bool showFoods,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.paddingMedium,
        0,
        AppSizes.paddingMedium,
        AppSizes.paddingLarge,
      ),
      child: Column(
        children: [
          if (showRestaurants && _restaurants.isNotEmpty) ...[
            _buildSectionTitle('Restaurants', '${_restaurants.length} places'),
            const SizedBox(height: AppSizes.paddingSmall),
            ..._restaurants.map(_buildRestaurantCard),
            if (showFoods && _foods.isNotEmpty)
              const SizedBox(height: AppSizes.paddingLarge),
          ],
          if (showFoods && _foods.isNotEmpty) ...[
            _buildSectionTitle('Food', '${_foods.length} dishes'),
            const SizedBox(height: AppSizes.paddingSmall),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _foods.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSizes.paddingMedium,
                mainAxisSpacing: AppSizes.paddingMedium,
                mainAxisExtent: 246,
              ),
              itemBuilder: (context, index) {
                return _buildFoodCard(_foods[index]);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFoodCard(MenuItemModel food) {
    final imageUrl = food.imageUrl ?? _homeImageForFood(food);
    final restaurant = _restaurantForFood(food);

    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const FoodDetailsScreen()),
        ),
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
                height: 112,
                width: double.infinity,
                child: Image.network(
                  imageUrl,
                  cacheWidth: 320,
                  cacheHeight: 224,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.primaryLight,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.fastfood_rounded,
                      color: AppColors.primary,
                      size: AppSizes.iconLarge,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingSmall + 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        restaurant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Formatters.formatCurrency(food.price),
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'No offer',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_shipping_outlined,
                            color: AppColors.textSecondary,
                            size: AppSizes.iconSmall,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${restaurant.deliveryTimeMinutes} min',
                              style: AppTextStyles.caption,
                            ),
                          ),
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.warning,
                            size: AppSizes.iconSmall,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${restaurant.rating.toStringAsFixed(1)} (${restaurant.reviewCount})',
                            style: AppTextStyles.caption,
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

  Widget _buildSectionTitle(String title, String countLabel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.titleMedium),
        Text(countLabel, style: AppTextStyles.caption),
      ],
    );
  }

  Widget _buildRestaurantCard(RestaurantModel restaurant) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingSmall),
      child: Material(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RestaurantMenuScreen(restaurant: restaurant),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.paddingSmall),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppSizes.inputRadius),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    _homeImagesByRestaurant[restaurant.id] ?? 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=700',
                    cacheWidth: 160,
                    cacheHeight: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.primary,
                      size: AppSizes.iconLarge,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        restaurant.nameKhmer ?? restaurant.cuisine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.warning,
                            size: AppSizes.iconSmall,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            restaurant.rating.toStringAsFixed(1),
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${restaurant.reviewCount})',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${restaurant.deliveryTimeMinutes} min',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              restaurant.categories.take(2).join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption,
                            ),
                          ),
                          Text(
                            restaurant.isOpen ? 'Open' : 'Closed',
                            style: AppTextStyles.caption.copyWith(
                              color: restaurant.isOpen
                                  ? AppColors.success
                                  : AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        restaurant.deliveryFee == 0
                            ? 'Free delivery · ${restaurant.address}'
                            : '${Formatters.formatCurrency(restaurant.deliveryFee)} delivery · ${restaurant.address}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
