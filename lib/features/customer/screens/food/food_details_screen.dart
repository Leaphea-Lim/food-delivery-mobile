import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/shared_widgets.dart';
import '../../models/food_detail_model.dart';

class FoodDetailsScreen extends StatefulWidget {
  final FoodDetailData food;

  const FoodDetailsScreen({
    super.key,
    this.food = FoodDetailMockData.classicBeefBurger,
  });

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  late String _selectedSize;
  late String _selectedSpice;
  final Set<String> _selectedToppings = {};
  final Set<String> _selectedSideDishes = {};
  final Set<String> _selectedDrinks = {};
  final TextEditingController _instructionsController = TextEditingController();
  int _quantity = 1;
  bool _isFavorite = false;

  FoodDetailData get _food => widget.food;

  @override
  void initState() {
    super.initState();
    _selectedSize = _food.sizes.first.name;
    _selectedSpice = _food.spiceLevels.first;
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  double get _unitPrice {
    final size = _food.sizes.firstWhere(
      (option) => option.name == _selectedSize,
    );
    final toppingPrice = _selectedOptionPrice(
      _food.toppings,
      _selectedToppings,
    );
    final sidePrice = _selectedOptionPrice(
      _food.sideDishes,
      _selectedSideDishes,
    );
    final drinkPrice = _selectedOptionPrice(_food.drinks, _selectedDrinks);
    return _food.basePrice + size.price + toppingPrice + sidePrice + drinkPrice;
  }

  double _selectedOptionPrice(
    List<FoodOption> options,
    Set<String> selectedOptions,
  ) {
    return options
        .where((option) => selectedOptions.contains(option.name))
        .fold(0, (total, option) => total + option.price);
  }

  double get _totalPrice => _unitPrice * _quantity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar()),
                  SliverToBoxAdapter(child: _buildFoodSummary()),
                  SliverToBoxAdapter(child: _buildCustomizationOptions()),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleIconButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          SizedBox(
            width: 56,
            height: 56,
            child: IconButton(
              onPressed: () => setState(() => _isFavorite = !_isFavorite),
              icon: Icon(
                _isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _isFavorite ? AppColors.error : AppColors.primary,
                size: AppSizes.iconMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    Color color = AppColors.textPrimary,
  }) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: AppSizes.iconMedium),
      ),
    );
  }

  Widget _buildFoodSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: _networkImage(_food.imageUrl, height: 238),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(
                Icons.storefront_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                _food.restaurantName,
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _food.name,
            style: AppTextStyles.heading.copyWith(
              color: AppColors.textPrimary,
              fontSize: 32,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                Formatters.formatCurrency(_food.basePrice),
                style: AppTextStyles.heading.copyWith(
                  color: AppColors.primary,
                  fontSize: 30,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.star_rounded,
                color: AppColors.statusPending,
                size: 24,
              ),
              const SizedBox(width: 4),
              Text(
                _food.rating.toStringAsFixed(1),
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.schedule_rounded,
                color: AppColors.textSecondary,
                size: 22,
              ),
              const SizedBox(width: 4),
              Text(_food.deliveryTime, style: AppTextStyles.subtitle),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _food.description,
            style: AppTextStyles.subtitle.copyWith(height: 1.5),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.near_me_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Free delivery',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${_food.deliveryTime} to your door',
                  style: AppTextStyles.subtitle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomizationOptions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Choose your size', 'Choose 1'),
          const SizedBox(height: 12),
          Row(
            children: _food.sizes
                .map(
                  (option) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: option == _food.sizes.first ? 8 : 0,
                      ),
                      child: _buildSizeOption(option),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 30),
          _buildSectionHeader('Toppings', 'Optional'),
          const SizedBox(height: 12),
          _buildCheckboxGroup(_food.toppings, _selectedToppings),
          const SizedBox(height: 30),
          _buildSectionHeader('Side dishes', 'Optional'),
          const SizedBox(height: 12),
          _buildCheckboxGroup(_food.sideDishes, _selectedSideDishes),
          const SizedBox(height: 30),
          _buildSectionHeader('Drinks', 'Optional'),
          const SizedBox(height: 12),
          _buildCheckboxGroup(_food.drinks, _selectedDrinks),
          const SizedBox(height: 30),
          _buildSectionHeader('Spice level', 'Choose 1'),
          const SizedBox(height: 12),
          Row(
            children: _food.spiceLevels
                .map(
                  (level) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: level == _food.spiceLevels.last ? 0 : 8,
                      ),
                      child: _buildSpiceOption(level),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          Text(
            '${_selectedSpice} selected · no extra charge',
            style: AppTextStyles.subtitle,
          ),
          const SizedBox(height: 30),
          _buildSectionHeader('Special instructions', 'Optional'),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _instructionsController,
            hintText:
                'Anything we should know? E.g. no onions, sauce on the side.',
            maxLines: 4,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String trailing) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.titleLarge.copyWith(fontSize: 22),
          ),
        ),
        Text(trailing, style: AppTextStyles.subtitle),
      ],
    );
  }

  Widget _buildSizeOption(FoodOption option) {
    final selected = _selectedSize == option.name;
    return InkWell(
      onTap: () => setState(() => _selectedSize = option.name),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(option.name, style: AppTextStyles.titleMedium),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  size: 26,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              Formatters.formatCurrency(_food.basePrice + option.price),
              style: AppTextStyles.subtitle.copyWith(
                color: selected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxGroup(
    List<FoodOption> options,
    Set<String> selectedOptions,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: options
            .map((option) => _buildCheckboxRow(option, selectedOptions))
            .toList(),
      ),
    );
  }

  Widget _buildCheckboxRow(FoodOption option, Set<String> selectedOptions) {
    final selected = selectedOptions.contains(option.name);
    return InkWell(
      onTap: () => setState(() {
        if (selected) {
          selectedOptions.remove(option.name);
        } else {
          selectedOptions.add(option.name);
        }
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              activeColor: AppColors.primary,
              onChanged: (_) => setState(() {
                if (selected) {
                  selectedOptions.remove(option.name);
                } else {
                  selectedOptions.add(option.name);
                }
              }),
            ),
            Expanded(child: Text(option.name, style: AppTextStyles.body)),
            Text(
              option.price == 0
                  ? 'Included'
                  : '+${Formatters.formatCurrency(option.price)}',
              style: AppTextStyles.subtitle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpiceOption(String level) {
    final selected = _selectedSpice == level;
    return InkWell(
      onTap: () => setState(() => _selectedSpice = level),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          level,
          style: AppTextStyles.titleMedium.copyWith(
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOrderInformation(),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildQuantityControl(),
                  const SizedBox(width: 12),
                  Expanded(child: _buildAddToCartButton()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderInformation() {
    final selectedAddOns = <String>[
      ..._selectedToppings,
      ..._selectedSideDishes,
      ..._selectedDrinks,
    ];
    final details = <String>[
      _selectedSize,
      if (selectedAddOns.isNotEmpty) selectedAddOns.join(', '),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_food.name, style: AppTextStyles.titleMedium),
                const SizedBox(height: 3),
                Text(
                  details.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            Formatters.formatCurrency(_totalPrice),
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControl() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildQuantityButton(
          icon: Icons.remove_rounded,
          enabled: _quantity > 1,
          onPressed: () => setState(() => _quantity--),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('$_quantity', style: AppTextStyles.titleMedium),
        ),
        _buildQuantityButton(
          icon: Icons.add_rounded,
          enabled: _quantity < 99,
          onPressed: () => setState(() => _quantity++),
        ),
      ],
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 52,
      height: 52,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: enabled
              ? AppColors.textPrimary
              : AppColors.textMuted,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Icon(icon, size: 22),
      ),
    );
  }

  Widget _buildAddToCartButton() {
    return SizedBox(
      height: AppSizes.buttonHeightSmall + 12,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${_food.name} added to cart.'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          ),
        ),
        child: Text('Add to Cart', style: AppTextStyles.button),
      ),
    );
  }

  Widget _networkImage(String url, {required double height}) {
    return Image.network(
      url,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        color: AppColors.primaryLight,
        alignment: Alignment.center,
        child: const Icon(
          Icons.fastfood_rounded,
          color: AppColors.primary,
          size: 48,
        ),
      ),
    );
  }
}
