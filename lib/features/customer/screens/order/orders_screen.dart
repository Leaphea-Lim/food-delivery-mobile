import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/shared_widgets.dart';
import '../../models/food_mock_data.dart';
import '../../models/order_model.dart';
import '../restaurant/restaurant_images.dart';

enum _OrderFilter { all, active, completed, cancelled }

/// Customer order history and active delivery screen.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final List<OrderModel> _orders;
  final TextEditingController _searchController = TextEditingController();
  _OrderFilter _selectedFilter = _OrderFilter.active;
  String _query = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _orders = List.of(FoodMockData.orders);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<OrderModel> get _visibleOrders {
    return _orders.where((order) {
      switch (_selectedFilter) {
        case _OrderFilter.all:
          return true;
        case _OrderFilter.active:
          return _isActive(order.status);
        case _OrderFilter.completed:
          return order.status == OrderStatus.completed;
        case _OrderFilter.cancelled:
          return order.status == OrderStatus.cancelled ||
              order.status == OrderStatus.rejected;
      }
    }).toList();
  }

  List<OrderModel> get _filteredOrders {
    return _visibleOrders.where(_matchesQuery).toList();
  }

  bool _matchesQuery(OrderModel order) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;

    final searchableText = [
      order.id,
      Formatters.formatOrderId(order.id),
      order.restaurantName,
      order.customerName,
      order.status.name,
      order.deliveryAddress,
      order.driverName ?? '',
      ...order.items.expand(
        (item) => [item.name, item.selectedOptions ?? '', item.note ?? ''],
      ),
    ].join(' ').toLowerCase();

    return searchableText.contains(query);
  }

  bool _isActive(OrderStatus status) {
    return {
      OrderStatus.pending,
      OrderStatus.confirmed,
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.readyForPickup,
      OrderStatus.pickedUp,
      OrderStatus.inDelivery,
    }.contains(status);
  }

  int _countFor(_OrderFilter filter) {
    return _orders.where((order) {
      switch (filter) {
        case _OrderFilter.all:
          return true;
        case _OrderFilter.active:
          return _isActive(order.status);
        case _OrderFilter.completed:
          return order.status == OrderStatus.completed;
        case _OrderFilter.cancelled:
          return order.status == OrderStatus.cancelled ||
              order.status == OrderStatus.rejected;
      }
    }).length;
  }

  String _dateText(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes.clamp(1, 59)} min ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }
    if (difference.inDays == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _restaurantImage(OrderModel order) {
    final restaurant = FoodMockData.restaurants.firstWhere(
      (item) => item.id == order.restaurantId,
      orElse: () => FoodMockData.restaurants.first,
    );
    return restaurantImageFor(restaurant);
  }

  void _openSearch() {
    setState(() => _isSearching = true);
  }

  void _closeSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeOrder = _orders.cast<OrderModel?>().firstWhere(
      (order) =>
          order != null && _isActive(order.status) && _matchesQuery(order),
      orElse: () => null,
    );
    final filteredOrders = _filteredOrders;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: AppColors.primary.withValues(alpha: 0.24),
        centerTitle: false,
        titleSpacing: AppSizes.paddingMedium,
        title: const Text('Orders'),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: Colors.white),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.paddingSmall),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _isSearching
                    ? AppColors.primaryLight
                    : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isSearching
                      ? AppColors.primary.withValues(alpha: 0.18)
                      : AppColors.border,
                ),
              ),
              child: IconButton(
                tooltip: _isSearching ? 'Close search' : 'Search orders',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: _isSearching ? _closeSearch : _openSearch,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    _isSearching ? Icons.close_rounded : Icons.search_rounded,
                    key: ValueKey(_isSearching),
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Material(
              color: AppColors.surface,
              elevation: 1,
              shadowColor: Colors.black.withValues(alpha: 0.06),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingMedium,
                  AppSizes.paddingMedium,
                  AppSizes.paddingMedium,
                  AppSizes.paddingSmall,
                ),
                child: Column(
                  children: [
                    if (_isSearching) ...[
                      SearchInputField(
                        controller: _searchController,
                        hintText: 'Search orders, restaurants, or items...',
                        onChanged: (value) => setState(() => _query = value),
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),
                    ],
                    _buildFilterTabs(),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.paddingMedium,
                  AppSizes.paddingLarge,
                  AppSizes.paddingMedium,
                  AppSizes.paddingXLarge,
                ),
                children: [
            if (_selectedFilter == _OrderFilter.active &&
                activeOrder != null) ...[
              Text('Current order', style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSizes.paddingSmall),
              _ActiveOrderCard(
                order: activeOrder,
                dateText: _dateText(activeOrder.createdAt),
                imageUrl: _restaurantImage(activeOrder),
                onTrack: () =>
                    _showMessage('Order tracking is static for now.'),
                onDetails: () => _showOrderDetails(activeOrder),
              ),
              const SizedBox(height: AppSizes.paddingLarge),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedFilter == _OrderFilter.active
                      ? 'Recent orders'
                      : 'Order history',
                  style: AppTextStyles.titleLarge,
                ),
                Text(
                  '${filteredOrders.length} ${filteredOrders.length == 1 ? 'order' : 'orders'}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            if (filteredOrders.isEmpty)
              EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: _query.trim().isEmpty
                    ? 'No orders found'
                    : 'No matching orders',
                description: _query.trim().isEmpty
                    ? 'Your orders will appear here after checkout.'
                    : 'Try an order number, restaurant, or item name.',
              )
            else
              for (final order in filteredOrders) ...[
                if (order.id != activeOrder?.id ||
                    _selectedFilter != _OrderFilter.active)
                  _HistoryOrderCard(
                    order: order,
                    dateText: _dateText(order.createdAt),
                    onTap: () => _showOrderDetails(order),
                  ),
                if (order.id != activeOrder?.id ||
                    _selectedFilter != _OrderFilter.active)
                  const SizedBox(height: AppSizes.paddingMedium),
                ],
          ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    const filters = [
      (_OrderFilter.all, 'All'),
      (_OrderFilter.active, 'Active'),
      (_OrderFilter.completed, 'Completed'),
      (_OrderFilter.cancelled, 'Cancelled'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var index = 0; index < filters.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSizes.paddingSmall),
            _FilterChip(
              label: filters[index].$2,
              count: _countFor(filters[index].$1),
              selected: _selectedFilter == filters[index].$1,
              onTap: () => setState(() => _selectedFilter = filters[index].$1),
            ),
          ],
        ],
      ),
    );
  }

  void _showOrderDetails(OrderModel order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RestaurantThumbnail(
                    imageUrl: _restaurantImage(order),
                    size: 48,
                  ),
                  const SizedBox(width: AppSizes.paddingSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Formatters.formatOrderId(order.id),
                          style: AppTextStyles.titleLarge,
                        ),
                        const SizedBox(height: AppSizes.paddingTiny),
                        Text(
                          order.restaurantName,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: AppSizes.paddingMedium),
              Text(
                'Order summary',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSizes.paddingSmall),
              for (final item in order.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.paddingSmall),
                  child: Row(
                    children: [
                      Text('${item.quantity}x', style: AppTextStyles.body),
                      const SizedBox(width: AppSizes.paddingSmall),
                      Expanded(
                        child: Text(item.name, style: AppTextStyles.body),
                      ),
                      Text(
                        Formatters.formatCurrency(item.totalPrice),
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                ),
              const Divider(),
              _DetailRow(
                label: 'Delivery address',
                value: order.deliveryAddress,
              ),
              _DetailRow(
                label: 'Total',
                value: Formatters.formatCurrency(order.total),
                emphasize: true,
              ),
              if (order.driverName != null)
                _DetailRow(label: 'Driver', value: order.driverName!),
              const SizedBox(height: AppSizes.paddingSmall),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingMedium,
            vertical: AppSizes.paddingSmall,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  color: selected ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Text(
                '$count',
                style: AppTextStyles.badge.copyWith(
                  color: selected ? Colors.white : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  final OrderModel order;
  final String dateText;
  final String imageUrl;
  final VoidCallback onTrack;
  final VoidCallback onDetails;

  const _ActiveOrderCard({
    required this.order,
    required this.dateText,
    required this.imageUrl,
    required this.onTrack,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RestaurantThumbnail(imageUrl: imageUrl, size: 56),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.restaurantName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium,
                    ),
                    const SizedBox(height: AppSizes.paddingTiny),
                    Text(
                      '${Formatters.formatOrderId(order.id)} · $dateText',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          _OrderProgress(status: order.status),
          const SizedBox(height: AppSizes.paddingMedium),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingSmall),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.60),
              borderRadius: BorderRadius.circular(AppSizes.inputRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in order.items)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppSizes.paddingTiny,
                    ),
                    child: Text(
                      '${item.quantity}x ${item.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: AppSizes.iconSmall,
              ),
              const SizedBox(width: AppSizes.paddingTiny),
              Expanded(
                child: Text(
                  order.deliveryAddress,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ),
              Text(
                Formatters.formatCurrency(order.total),
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (order.driverName != null) ...[
            const SizedBox(height: AppSizes.paddingSmall),
            Row(
              children: [
                const Icon(
                  Icons.delivery_dining_outlined,
                  color: AppColors.textSecondary,
                  size: AppSizes.iconSmall,
                ),
                const SizedBox(width: AppSizes.paddingTiny),
                Text(
                  'Driver: ${order.driverName}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSizes.paddingMedium),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDetails,
                  child: const Text('View details'),
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: FilledButton(
                  onPressed: onTrack,
                  child: const Text('Track order'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RestaurantThumbnail extends StatelessWidget {
  final String imageUrl;
  final double size;

  const _RestaurantThumbnail({required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 2).round(),
        cacheHeight: (size * 2).round(),
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          color: AppColors.primaryLight,
          alignment: Alignment.center,
          child: Icon(
            Icons.restaurant_rounded,
            color: AppColors.primary,
            size: size * 0.48,
          ),
        ),
      ),
    );
  }
}

class _OrderProgress extends StatelessWidget {
  final OrderStatus status;

  const _OrderProgress({required this.status});

  int get _currentStep {
    switch (status) {
      case OrderStatus.pending:
      case OrderStatus.confirmed:
      case OrderStatus.accepted:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.readyForPickup:
      case OrderStatus.pickedUp:
      case OrderStatus.inDelivery:
        return 2;
      case OrderStatus.completed:
        return 3;
      case OrderStatus.cancelled:
      case OrderStatus.rejected:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Confirmed', 'Preparing', 'On the way', 'Delivered'];
    final currentStep = _currentStep;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.paddingSmall,
        AppSizes.paddingMedium,
        AppSizes.paddingSmall,
        AppSizes.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.inputRadius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (var index = 0; index < labels.length; index++) ...[
                _ProgressDot(
                  active: index <= currentStep,
                  completed: index < currentStep,
                ),
                if (index < labels.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index < currentStep
                          ? AppColors.primary
                          : AppColors.primaryLight,
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < labels.length; index++)
                Expanded(
                  child: Text(
                    labels[index],
                    textAlign: index == 0
                        ? TextAlign.left
                        : index == labels.length - 1
                        ? TextAlign.right
                        : TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: index <= currentStep
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontWeight: index == currentStep
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressDot extends StatelessWidget {
  final bool active;
  final bool completed;

  const _ProgressDot({required this.active, required this.completed});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.primaryLight,
        shape: BoxShape.circle,
      ),
      child: Icon(
        completed ? Icons.check_rounded : Icons.circle,
        size: completed ? 15 : 8,
        color: active ? Colors.white : AppColors.textMuted,
      ),
    );
  }
}

class _HistoryOrderCard extends StatelessWidget {
  final OrderModel order;
  final String dateText;
  final VoidCallback onTap;

  const _HistoryOrderCard({
    required this.order,
    required this.dateText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrderCard(
          orderId: order.id,
          dateText: dateText,
          status: order.status,
          itemCount: order.items.length,
          totalAmount: order.total,
          restaurantOrCustomerName: order.restaurantName,
          onTap: onTap,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.chevron_right_rounded),
            label: const Text('View details'),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;

  const _DetailRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingTiny),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: AppTextStyles.caption)),
          const SizedBox(width: AppSizes.paddingMedium),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: emphasize
                  ? AppTextStyles.titleMedium.copyWith(color: AppColors.primary)
                  : AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }
}
