import 'package:material_ui/material_ui.dart';

// Shared styles
import 'package:food_delivery/core/constants/app_sizes.dart';
import 'package:food_delivery/constants/app_colors.dart';
import 'package:food_delivery/constants/app_text_styles.dart';

import '../models/restaurant_profile.dart';

class RestaurantProfileScreen extends StatelessWidget {
  const RestaurantProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const profile = demoRestaurantProfile;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.surface,
        title: const Text('Profile', style: AppTextStyles.titleLarge),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const Padding(
            padding: EdgeInsets.only(right: AppSizes.paddingMedium),
            child: CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person_outline, color: AppColors.textWhite),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        children: [
          _SectionCard(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: AppSizes.paddingXLarge,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      'GG',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.textWhite,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.name, style: AppTextStyles.titleMedium),
                        const Text('Restaurant partner',
                            style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingMedium),
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingSmall),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppSizes.inputRadius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.circle,
                        size: AppSizes.paddingSmall, color: AppColors.secondary),
                    const SizedBox(width: AppSizes.paddingSmall),
                    Expanded(
                      child: Text(
                        'Store open · Accepting orders',
                        style: AppTextStyles.badge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          _SectionCard(
            children: [
              const Text('Restaurant Information',
                  style: AppTextStyles.titleMedium),
              _InfoRow(Icons.location_on_outlined, 'Address', profile.address),
              _InfoRow(Icons.access_time, 'Opening hours', profile.openingHours),
              _InfoRow(Icons.phone_outlined, 'Phone', profile.phone),
              _InfoRow(Icons.email_outlined, 'Email', profile.email),
            ],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          SizedBox(
            height: AppSizes.buttonHeight,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                ),
              ),
              onPressed: () {
                // TODO: open the edit screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Edit coming soon')),
                );
              },
              child: const Text('Edit Profile', style: AppTextStyles.button),
            ),
          ),
        ],
      ),
      // TODO: replace with the team's shared bottom bar if there is one
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 4,
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Sales'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.paddingMedium),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.iconMedium, color: AppColors.primary),
          const SizedBox(width: AppSizes.paddingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.paddingTiny),
                Text(value, style: AppTextStyles.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}