import 'package:material_ui/material_ui.dart';

// Shared styles
import 'package:food_delivery/core/constants/app_sizes.dart';
import 'package:food_delivery/constants/app_colors.dart';
import 'package:food_delivery/constants/app_text_styles.dart';

import '../../models/screens/review_target.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final _comment = TextEditingController();
  int _restaurantStars = 0;
  int _driverStars = 0;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    // Static UI: nothing is saved or sent
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thank you for your review!')),
    );
    setState(() {
      _restaurantStars = 0;
      _driverStars = 0;
      _comment.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const data = demoReviewTarget;
    const gap = SizedBox(height: AppSizes.paddingMedium);
    final canSubmit = _restaurantStars > 0 && _driverStars > 0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Rating & Review', style: AppTextStyles.titleLarge),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Order ${data.orderId}',
                  style: AppTextStyles.caption, textAlign: TextAlign.center),
              gap,
              _RatingCard(
                icon: Icons.restaurant,
                title: 'Rate the restaurant',
                name: data.restaurantName,
                stars: _restaurantStars,
                onChanged: (value) => setState(() => _restaurantStars = value),
              ),
              gap,
              _RatingCard(
                icon: Icons.delivery_dining,
                title: 'Rate your driver',
                name: data.driverName,
                stars: _driverStars,
                onChanged: (value) => setState(() => _driverStars = value),
              ),
              gap,
              TextField(
                controller: _comment,
                maxLines: 4,
                maxLength: 300,
                decoration: InputDecoration(
                  hintText: 'Write your comment...',
                  filled: true,
                  fillColor: AppColors.cardBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.inputRadius),
                  ),
                ),
              ),
              gap,
              SizedBox(
                height: AppSizes.buttonHeight,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.buttonRadius),
                    ),
                  ),
                  onPressed: canSubmit ? _submit : null,
                  child: const Text('Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingCard extends StatelessWidget {
  const _RatingCard({
    required this.icon,
    required this.title,
    required this.name,
    required this.stars,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String name;
  final int stars;
  final ValueChanged<int> onChanged;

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
        children: [
          CircleAvatar(
            radius: AppSizes.iconLarge,
            backgroundColor: AppColors.primaryLight,
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Text(title, style: AppTextStyles.titleMedium),
          Text(name, style: AppTextStyles.subtitle),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i star',
                  onPressed: () => onChanged(i),
                  icon: Icon(
                    i <= stars ? Icons.star : Icons.star_border,
                    size: AppSizes.iconLarge,
                    color: AppColors.statusPending,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}