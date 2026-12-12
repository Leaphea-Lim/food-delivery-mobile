import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/shared_widgets.dart';
import '../food/food_details_screen.dart';
import '../search/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  String _selectedCategory = 'All';
  int _selectedNavigationIndex = 0;
  String _restaurantFilter = 'Top rated';
  final PageController _featuredPageController = PageController(
    viewportFraction: 0.9,
  );
  Timer? _featuredAutoPlayTimer;
  int _featuredPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _featuredAutoPlayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_featuredPageController.hasClients) return;
      final nextPage = (_featuredPageIndex + 1) % _featuredDeals.length;
      _featuredPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _featuredAutoPlayTimer?.cancel();
    _featuredPageController.dispose();
    super.dispose();
  }

  static const _categories =
      <({IconData? icon, String? imageUrl, String name})>[
        (
          icon: null,
          imageUrl: 'https://media.istockphoto.com/id/1309015786/photo/cheeseburger.jpg?b=1&s=612x612&w=0&k=20&c=kJoPupUSUqTh4pIpNOSv01v7RwnQKjeaAD0wPvII1ZE=',
          name: 'Burgers',
        ),
        (
          icon: null,
          imageUrl: 'https://media.istockphoto.com/id/1697714941/photo/3d-rice-bag-with-scoop-icon.jpg?b=1&s=612x612&w=0&k=20&c=Uw5NR35Leq2hb92f31IYOBFHXUll2xIGnz68TyVtWRc=',
          name: 'Asian Rice',
        ),
        (
          icon: null,
          imageUrl: 'https://media.istockphoto.com/id/1955726084/photo/3d-big-pizza-icon.jpg?b=1&s=612x612&w=0&k=20&c=4BjOx4b3nN1I9ohiC_bSeK5amyI0XRHDjZg7UW5wMOg=',
          name: 'Pizza',
        ),
        (
          icon: null,
          imageUrl: 'https://media.istockphoto.com/id/1439387097/photo/3d-rendering-of-fried-chicken-fast-food-icon.jpg?b=1&s=612x612&w=0&k=20&c=pOm4ab_zR8tj_k8dhpDCT4JqdEDHikwQLSXHwsA6SqE=',
          name: 'Chicken',
        ),
        (
          icon: null,
          imageUrl: 'https://media.istockphoto.com/id/543444782/photo/drink-can.jpg?b=1&s=612x612&w=0&k=20&c=8ZvGV-BVci7Di8riIk1_3UkpeZRRVBrg5qsSH4Pv580=',
          name: 'Drinks',
        ),
        (
          icon: null,
          imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3s2MHgLK6MI3BUHe8sONhF2nnrWNex-b-sjNetSmA4w&s=10',
          name: 'Desserts',
        ),
        (
          icon: null,
          imageUrl: 'https://media.istockphoto.com/id/1306977521/photo/shopping-cart-with-different-food-products.webp?a=1&b=1&s=612x612&w=0&k=20&c=Zsl-hx7K1Ogqy_YEYyLldyP7Q9tx2AEmXolKKIhOvG0=',
          name: 'Mart',
        ),
        (
          icon: null,
          imageUrl: 'https://media.istockphoto.com/id/2270714792/photo/asian-food-3d-icon-salad-bowl-lettuce-cucumber-tomato-vegetable-garnish-on-transparency.webp?a=1&b=1&s=612x612&w=0&k=20&c=tRPGuTbQ9lHinKKXf49Ryzk6di2uWMls4H_pcZjwIO0=',
          name: 'Healthy',
        ),
      ];

  static const _featuredDeals = [
    _FeaturedDeal(
      title: 'Super Feast Combo',
      description: 'Burger, fries & a cold drink',
      price: r'$15.99',
      oldPrice: r'$24.50',
      discount: '35% OFF',
      image: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=1000',
    ),
    _FeaturedDeal(
      title: 'Mega Burger Meal',
      description: 'Double burger with crispy fries',
      price: r'$11.99',
      oldPrice: r'$18.00',
      discount: '30% OFF',
      image:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=1000',
    ),
    _FeaturedDeal(
      title: 'Family Pizza Set',
      description: 'Large pizza made for sharing',
      price: r'$19.99',
      oldPrice: r'$27.00',
      discount: '25% OFF',
      image:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=1000',
    ),
    _FeaturedDeal(
      title: 'BBQ Ribs Order Set',
      description: 'Smoky ribs with sides and sauce',
      price: r'$18.50',
      oldPrice: r'$23.00',
      discount: '20% OFF',

      image:
          'https://images.unsplash.com/photo-1529193591184-b1d58069ecdd?w=1000',
    ),
    _FeaturedDeal(
      title: 'Crispy Chicken Set',
      description: 'Crispy chicken, fries & dipping sauce',
      price: r'$13.50',
      oldPrice: r'$17.00',
      discount: '20% OFF',

      image:
          'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=1000',
    ),
  ];

  static const _restaurants = [
    _RestaurantData(
      name: 'Rose Garden',
      cuisine: 'Burgers · Fast Food',
      rating: '4.7',
      image:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=700',
    ),
    _RestaurantData(
      name: 'Basil & Bowl',
      cuisine: 'Pizza · Italian',
      rating: '4.8',
      image:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=700',
    ),
    _RestaurantData(
      name: 'Brew Society',
      cuisine: 'Coffee · Drinks',
      rating: '4.8',
      image:
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=700',
    ),
    _RestaurantData(
      name: 'Green Bowl',
      cuisine: 'Healthy · Salads',
      rating: '4.6',
      image:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=700',
    ),
    _RestaurantData(
      name: 'Lok Lak House',
      cuisine: 'Asian · Rice',
      rating: '4.8',
      image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=700',
    ),
    _RestaurantData(
      name: 'Chicken Rice Co.',
      cuisine: 'Chicken · Rice',
      rating: '4.7',
      image:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=700',
    ),
    _RestaurantData(
      name: 'Noodle Hub',
      cuisine: 'Asian · Noodles',
      rating: '4.6',
      image:
          'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=700',
    ),
    _RestaurantData(
      name: 'Burger Lab',
      cuisine: 'Burgers · Fast Food',
      rating: '4.7',
      image: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=700',
    ),
  ];

  static const _foods = [
    _FoodData(
      name: 'Classic Beef Burger',
      restaurant: 'Rose Garden',
      rating: 4.7,
      time: '20 min',
      delivery: 'Free delivery',
      price: 12,
      category: 'Burgers',
      image:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=700',
    ),
    _FoodData(
      name: 'Pizza Calzone',
      restaurant: 'Basil & Bowl',
      rating: 4.6,
      time: '20 min',
      delivery: r'$0.99 delivery',
      price: 16,
      category: 'Pizza',
      image:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=700',
    ),
    _FoodData(
      name: 'Iced Oat Latte',
      restaurant: 'Brew Society',
      rating: 4.8,
      time: '15 min',
      delivery: r'$0.99 delivery',
      price: 5,
      category: 'Drinks',
      image:
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=700',
    ),
    _FoodData(
      name: 'Green Goddess Bowl',
      restaurant: 'Basil & Bowl',
      rating: 4.8,
      time: '15 min',
      delivery: 'Free delivery',
      price: 13,
      category: 'Healthy',
      image:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=700',
    ),
    _FoodData(
      name: 'Beef Lok Lak',
      restaurant: 'Lok Lak House',
      rating: 4.8,
      time: '18 min',
      delivery: 'Free delivery',
      price: 8.5,
      category: 'Asian Rice',
      image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=700',
    ),
    _FoodData(
      name: 'Chicken Rice',
      restaurant: 'Chicken Rice Co.',
      rating: 4.7,
      time: '12 min',
      delivery: r'$0.99 delivery',
      price: 6.5,
      category: 'Chicken',
      image:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=700',
    ),
  ];

  List<_FoodData> get _visibleFoods {
    return _foods.where((food) {
      final matchesCategory =
          _selectedCategory == 'All' || food.category == _selectedCategory;
      final searchText = '${food.name} ${food.restaurant}'.toLowerCase();
      final matchesSearch = searchText.contains(_query.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<_RestaurantData> get _visibleRestaurants {
    final restaurants = [..._restaurants];
    if (_restaurantFilter == 'Top rated') {
      restaurants.sort(
        (first, second) =>
            double.parse(second.rating).compareTo(double.parse(first.rating)),
      );
    }
    return restaurants;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.only(bottom: 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF5B21B6),
                      Color(0xFF7C3AED),
                      Color(0xFFEDE9FE),
                      Colors.white,
                    ],
                    stops: [0.0, 0.42, 0.82, 1.0],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                child: Column(children: [_buildHeader(), _buildCategories()]),
              ),
            ),
            SliverToBoxAdapter(child: _buildFeaturedDeals()),
            SliverToBoxAdapter(child: _buildRestaurantSectionHeader()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      _buildRestaurantTile(_visibleRestaurants[index]),
                  childCount: _visibleRestaurants.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 180,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _buildSectionTitle('Recommended for you'),
            ),
            _buildFoodGrid(_visibleFoods),
            SliverToBoxAdapter(child: _buildSectionTitle('Popular near you')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              sliver: SliverList.separated(
                itemCount: _visibleFoods.length > 4 ? 4 : _visibleFoods.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _buildPopularFood(_visibleFoods[index]),
              ),
            ),
            SliverToBoxAdapter(child: _buildSectionTitle('Special offers')),
            SliverToBoxAdapter(
              child: _buildOfferTile(
                title: 'Smoked BBQ Ribs Box',
                restaurant: 'Smoke & Barrel Smokehouse',
                price: r'$19.90',
                rating: '4.8',
                time: '25 min',
                delivery: 'Free delivery',
                image: 'https://images.unsplash.com/photo-1529193591184-b1d58069ecdd?w=700',
              ),
            ),
            SliverToBoxAdapter(
              child: _buildOfferTile(
                title: 'Spicy Tonkotsu Ramen Set',
                restaurant: 'Ramen House Tokyo',
                price: r'$16.50',
                rating: '4.9',
                time: '20 min',
                delivery: 'Free delivery',
                image: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=700',
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 18)),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Location',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 1),
          Row(
            children: [
              const Icon(Icons.near_me, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Street 302, BKK 1',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '25–35 min delivery  ·  \$0.99 fee',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () =>
                    _showMessage('Notifications will be available soon.'),
                icon: const Icon(Icons.notifications_none, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SearchInputField(
                  hintText: 'Search food or restaurants',
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: IconButton(
                  tooltip: 'Filter',
                  onPressed: _showFilterSheet,
                  icon: const Icon(
                    Icons.tune,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: 94,
        ),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = _selectedCategory == category.name;
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() {
              _selectedCategory = selected ? 'All' : category.name;
            }),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryLight
                        : const Color(0xFFF5EDFF),
                    borderRadius: BorderRadius.circular(20),
                    border: selected
                        ? Border.all(color: AppColors.primary, width: 1.5)
                        : null,
                  ),
                  child: category.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: _networkImage(
                            category.imageUrl!,
                            width: 64,
                            height: 64,
                          ),
                        )
                      : Icon(
                          category.icon,
                          size: 32,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                ),
                const SizedBox(height: 7),
                Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedDeals() {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Featured deals',
                    style: AppTextStyles.titleLarge,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 238,
            child: PageView.builder(
              controller: _featuredPageController,
              itemCount: _featuredDeals.length,
              onPageChanged: (index) {
                setState(() => _featuredPageIndex = index);
              },
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _buildFeaturedDealCard(_featuredDeals[index]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _featuredDeals.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: index == _featuredPageIndex ? 20 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: index == _featuredPageIndex
                      ? AppColors.primary
                      : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedDealCard(_FeaturedDeal deal) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _networkImage(deal.image, width: double.infinity, height: 238),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),

            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          deal.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          deal.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        deal.discount,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            deal.price,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            deal.oldPrice,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDealCard({
    required String title,
    required String description,
    required String price,
    required String oldPrice,
    required String discount,
    required String image,
  }) {
    return Container(
      width: 300,
      margin: const EdgeInsets.only(right: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _networkImage(image, height: 155, width: double.infinity),
              Positioned(
                top: 12,
                left: 12,
                child: _pill(discount, color: AppColors.primary),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => _showMessage('Added to favorites.'),
                  icon: const Icon(Icons.favorite_border, color: Colors.white),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _pill(
                  '1 SET COMBO',
                  color: AppColors.primaryLight,
                  textColor: AppColors.primary,
                ),
                const SizedBox(height: 7),
                Text(title, style: AppTextStyles.titleMedium),
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      price,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      oldPrice,
                      style: AppTextStyles.subtitle.copyWith(
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => _showMessage('Deal selected.'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Order Set Now'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.titleLarge.copyWith(fontSize: 21),
            ),
          ),
          TextButton(
            onPressed: () => _showMessage('$title: see all selected.'),
            child: const Text(
              'See all',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Restaurants',
                  style: AppTextStyles.titleLarge.copyWith(fontSize: 21),
                ),
              ),
              const SizedBox(width: 4),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _restaurantFilter,
                  isDense: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Top rated',
                      child: Text('Top rated'),
                    ),
                    DropdownMenuItem(
                      value: 'All restaurants',
                      child: Text('All '),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _restaurantFilter = value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Popular places near Street 302, BKK 1',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantTile(_RestaurantData restaurant) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _networkImage(
                  restaurant.image,
                  height: 110,
                  width: double.infinity,
                ),
              ),

              Positioned(
                top: 0,
                right: 6,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _showMessage('Added to favorites.'),
                  icon: const Icon(
                    Icons.favorite_border,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            restaurant.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.restaurant_menu_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  restaurant.cuisine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ),
              const Icon(
                Icons.star_rounded,
                size: 16,
                color: AppColors.statusPending,
              ),
              const SizedBox(width: 2),
              Text(
                restaurant.rating,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  SliverList _buildFoodGrid(List<_FoodData> foods) {
    return SliverList.separated(
      itemCount: foods.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final food = foods[index];
        return _buildOfferTile(
          title: food.name,
          restaurant: food.restaurant,
          price: Formatters.formatCurrency(food.price),
          rating: food.rating.toStringAsFixed(1),
          time: food.time,
          delivery: food.delivery,
          image: food.image,
        );
      },
    );
  }

  Widget _buildPopularFood(_FoodData food) {
    final borderRadius = BorderRadius.circular(22);

    return Material(
      color: Colors.white,
      borderRadius: borderRadius,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: food.name == 'Classic Beef Burger'
            ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FoodDetailsScreen(),
                  ),
                )
            : null,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: borderRadius,
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _networkImage(food.image, width: 100, height: 112),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(food.name, style: AppTextStyles.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      food.restaurant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.subtitle,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppColors.statusPending,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          food.rating.toStringAsFixed(1),
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 3),
                        Text(food.time, style: AppTextStyles.caption),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.local_shipping_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            food.delivery,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      Formatters.formatCurrency(food.price),
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.primary,
                        fontSize: 19,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Material(
                color: AppColors.secondary,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => _showMessage('${food.name} added to cart.'),
                  customBorder: const CircleBorder(),
                  child: const Padding(
                    padding: EdgeInsets.all(9),
                    child: Icon(Icons.add_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfferTile({
    required String title,
    required String restaurant,
    required String price,
    required String rating,
    required String time,
    required String delivery,
    required String image,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _networkImage(image, width: 90, height: 90),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  restaurant,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: AppColors.statusPending,
                    ),
                    const SizedBox(width: 2),
                    Text(rating, style: AppTextStyles.caption),
                    const SizedBox(width: 7),
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 2),
                    Text(time, style: AppTextStyles.caption),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        delivery,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  price,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.secondary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => _showMessage('$title added to cart.'),
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(9),
                child: Icon(Icons.add_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _networkImage(
    String url, {
    required double width,
    required double height,
  }) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: AppColors.primaryLight,
        alignment: Alignment.center,
        child: const Icon(Icons.restaurant, color: AppColors.primary, size: 30),
      ),
    );
  }

  Widget _pill(
    String text, {
    required Color color,
    Color textColor = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: AppTextStyles.badge.copyWith(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose a category', style: AppTextStyles.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    [
                      'All',
                      ..._categories.map((category) => category.name),
                    ].map((category) {
                      return ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (_) {
                          setState(() => _selectedCategory = category);
                          Navigator.pop(context);
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.restaurant_menu, 'Food'),
      (Icons.search, 'Search'),
      (Icons.receipt_long, 'Order'),
      (Icons.person_outline, 'Profile'),
    ];

    return NavigationBar(
      selectedIndex: _selectedNavigationIndex,
      onDestinationSelected: (index) {
        if (index == 2) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const SearchScreen(),
            ),
          );
          return;
        }
        setState(() => _selectedNavigationIndex = index);
        if (index != 0) {
          _showMessage('${items[index].$2} screen will be connected later.');
        }
      },
      destinations: items
          .map(
            (item) =>
                NavigationDestination(icon: Icon(item.$1), label: item.$2),
          )
          .toList(),
    );
  }
}

class _RestaurantData {
  final String name;
  final String cuisine;
  final String rating;
  final String image;

  const _RestaurantData({
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.image,
  });
}

class _FeaturedDeal {
  final String title;
  final String description;
  final String price;
  final String oldPrice;
  final String discount;
  final String image;

  const _FeaturedDeal({
    required this.title,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.discount,
    required this.image,
  });
}

class _FoodData {
  final String name;
  final String restaurant;
  final double rating;
  final String time;
  final String delivery;
  final double price;
  final String category;
  final String image;

  const _FoodData({
    required this.name,
    required this.restaurant,
    required this.rating,
    required this.time,
    required this.delivery,
    required this.price,
    required this.category,
    required this.image,
  });
}
