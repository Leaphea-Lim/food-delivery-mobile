import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../models/food_mock_data.dart';
import '../../models/restaurant_model.dart';
import 'restaurant_images.dart';
import 'restaurant_menu_screen.dart';

/// Static list of restaurants from the lead-approved customer mock data.
class RestaurantsScreen extends StatelessWidget {
  const RestaurantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Restaurants'),
        titleTextStyle: AppTextStyles.titleMedium,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.paddingMedium,
          AppSizes.paddingSmall,
          AppSizes.paddingMedium,
          AppSizes.paddingXLarge,
        ),
        itemCount: FoodMockData.restaurants.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: AppSizes.paddingMedium),
        itemBuilder: (context, index) => _RestaurantListCard(
          restaurant: FoodMockData.restaurants[index],
        ),
      ),
    );
  }
}

class _RestaurantListCard extends StatelessWidget {
  final RestaurantModel restaurant;

  const _RestaurantListCard({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RestaurantMenuScreen(
              restaurant: restaurant,
              imageUrl: restaurantImageFor(restaurant),
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.paddingSmall),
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
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.inputRadius),
                child: Image.network(
                  restaurantImageFor(restaurant),
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                  cacheWidth: 176,
                  cacheHeight: 176,
                  errorBuilder: (_, __, ___) => Container(
                    width: 88,
                    height: 88,
                    color: AppColors.primaryLight,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.primary,
                    ),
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: AppSizes.paddingTiny),
                    Text(restaurant.cuisine, style: AppTextStyles.caption),
                    const SizedBox(height: AppSizes.paddingSmall),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.warning,
                          size: AppSizes.iconSmall,
                        ),
                        const SizedBox(width: AppSizes.paddingTiny),
                        Text(
                          '${restaurant.rating.toStringAsFixed(1)} (${restaurant.reviewCount})',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(width: AppSizes.paddingSmall),
                        Text(
                          '${restaurant.deliveryTimeMinutes} min',
                          style: AppTextStyles.caption,
                        ),
                      ],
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
    );
  }
}
