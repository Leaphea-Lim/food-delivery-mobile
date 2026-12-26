import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/shared_widgets.dart';
import '../../models/food_mock_data.dart';
import '../../models/order_model.dart';
import '../restaurant/restaurant_images.dart';

/// Static customer order details and delivery tracking screen.
class OrderDetailsScreen extends StatelessWidget {
  final OrderModel? order;

  const OrderDetailsScreen({super.key, this.order});

  @override
  Widget build(BuildContext context) {
    final currentOrder = order ?? FoodMockData.orders.first;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: AppColors.primary.withValues(alpha: 0.24),
        titleSpacing: 0,
        title: const Text('Order details'),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: Colors.white),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          side: BorderSide(color: AppColors.primaryHover, width: 1),
        ),
        
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.paddingMedium,
            AppSizes.paddingLarge,
            AppSizes.paddingMedium,
            AppSizes.paddingXLarge,
          ),
          children: [
            _OrderStatusCard(order: currentOrder),
            const SizedBox(height: AppSizes.paddingMedium),
            _OrderItemsCard(order: currentOrder),
            const SizedBox(height: AppSizes.paddingMedium),
            _DeliveryAddressCard(order: currentOrder),
            const SizedBox(height: AppSizes.paddingMedium),
            _PaymentSummaryCard(order: currentOrder),
            const SizedBox(height: AppSizes.paddingMedium),
            _DriverCard(
              order: currentOrder,
              onCall: currentOrder.driverPhone == null
                  ? null
                  : () => _showMessage(context, 'Calling the driver is static for now.'),
            ),
            const SizedBox(height: AppSizes.paddingLarge),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _showMessage(
                  context,
                  currentOrder.status == OrderStatus.completed
                      ? 'Reordering is static for now.'
                      : 'Order tracking is static for now.',
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      currentOrder.status == OrderStatus.completed
                          ? Icons.refresh_rounded
                          : Icons.location_searching_rounded,
                    ),
                    const SizedBox(width: AppSizes.paddingSmall),
                    Text(
                      currentOrder.status == OrderStatus.completed
                          ? 'Order again'
                          : 'Track order',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String restaurantImage(OrderModel order) {
    final restaurant = FoodMockData.restaurants.firstWhere(
      (item) => item.id == order.restaurantId,
      orElse: () => FoodMockData.restaurants.first,
    );
    return restaurantImageFor(restaurant);
  }

  static String statusMessage(OrderModel order) {
    switch (order.status) {
      case OrderStatus.pending:
      case OrderStatus.confirmed:
      case OrderStatus.accepted:
        return 'Order confirmed';
      case OrderStatus.preparing:
        return 'The kitchen is preparing your order';
      case OrderStatus.readyForPickup:
      case OrderStatus.pickedUp:
      case OrderStatus.inDelivery:
        return 'Picked up from ${order.restaurantName}';
      case OrderStatus.completed:
        return 'Order delivered successfully';
      case OrderStatus.cancelled:
      case OrderStatus.rejected:
        return 'This order was cancelled';
    }
  }

  static int currentStep(OrderStatus status) {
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

  static String timeLabel(DateTime date) {
    final hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }
}

class _OrderStatusCard extends StatelessWidget {
  final OrderModel order;

  const _OrderStatusCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _DetailsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingSmall),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppSizes.inputRadius),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RestaurantImage(
                  imageUrl: OrderDetailsScreen.restaurantImage(order),
                  size: 60,
                ),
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
                        '${Formatters.formatOrderId(order.id)} · ${OrderDetailsScreen.timeLabel(order.createdAt)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.paddingTiny),
                StatusBadge(status: order.status),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.paddingLarge),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order status', style: AppTextStyles.titleMedium),
              Flexible(
                child: Container(
                  margin: const EdgeInsets.only(left: AppSizes.paddingSmall),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingSmall,
                    vertical: AppSizes.paddingTiny,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppSizes.badgeRadius),
                  ),
                  child: Text(
                    OrderDetailsScreen.statusMessage(order),
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.badge.copyWith(color: AppColors.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          _DeliveryTimeline(order: order),
        ],
      ),
    );
  }
}

class _DeliveryTimeline extends StatelessWidget {
  final OrderModel order;

  const _DeliveryTimeline({required this.order});

  @override
  Widget build(BuildContext context) {
    const labels = ['Confirmed', 'Preparing', 'On the way', 'Delivered'];
    final current = OrderDetailsScreen.currentStep(order.status);

    return Column(
      children: [
        for (var index = 0; index < labels.length; index++)
          _TimelineRow(
            title: labels[index],
            subtitle: _subtitle(index, current),
            state: index < current
                ? _TimelineState.completed
                : index == current
                    ? _TimelineState.current
                    : _TimelineState.upcoming,
            isLast: index == labels.length - 1,
          ),
      ],
    );
  }

  String _subtitle(int index, int current) {
    switch (index) {
      case 0:
        return OrderDetailsScreen.timeLabel(order.createdAt);
      case 1:
        return current >= 1
            ? 'Kitchen is preparing your order'
            : 'Waiting for the restaurant';
      case 2:
        return current >= 2
            ? 'Picked up from ${order.restaurantName}'
            : 'Waiting for pickup';
      default:
        return order.status == OrderStatus.completed
            ? 'Delivered successfully'
            : 'Estimated after delivery';
    }
  }
}

enum _TimelineState { completed, current, upcoming }

class _TimelineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final _TimelineState state;
  final bool isLast;

  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.state,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = state != _TimelineState.upcoming;
    final color = isActive ? AppColors.primary : AppColors.inputBorder;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40,
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: state == _TimelineState.upcoming
                      ? AppColors.surface
                      : AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Icon(
                  state == _TimelineState.completed
                      ? Icons.check_rounded
                      : state == _TimelineState.current
                          ? Icons.delivery_dining_rounded
                          : Icons.circle_outlined,
                  color: state == _TimelineState.upcoming
                      ? AppColors.textMuted
                      : Colors.white,
                  size: state == _TimelineState.current ? 18 : 17,
                ),
              ),
              if (!isLast)
                SizedBox(
                  height: 48,
                  child: Center(
                    child: Container(
                      width: 2,
                      color: isActive ? AppColors.primary : AppColors.inputBorder,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.paddingSmall),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.paddingSmall,
              AppSizes.paddingTiny,
              AppSizes.paddingSmall,
              AppSizes.paddingMedium,
            ),
            decoration: state == _TimelineState.current
                ? BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(AppSizes.inputRadius),
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: isActive
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingTiny),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: state == _TimelineState.current
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: state == _TimelineState.current
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderItemsCard extends StatelessWidget {
  final OrderModel order;

  const _OrderItemsCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _DetailsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Order items', style: AppTextStyles.titleMedium),
              Text(
                Formatters.formatOrderId(order.id),
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingMedium),
          for (final item in order.items) ...[
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingSmall),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.inputRadius),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${item.quantity}x',
                      style: AppTextStyles.badge.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: AppTextStyles.body),
                        if (item.selectedOptions != null) ...[
                          const SizedBox(height: AppSizes.paddingTiny),
                          Text(
                            item.selectedOptions!,
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingSmall),
                  Text(
                    Formatters.formatCurrency(item.totalPrice),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (item != order.items.last)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSizes.paddingSmall),
                child: Divider(height: 1),
              ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryAddressCard extends StatelessWidget {
  final OrderModel order;

  const _DeliveryAddressCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _DetailsCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.location_on_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: AppSizes.paddingSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Delivery address', style: AppTextStyles.titleMedium),
                const SizedBox(height: AppSizes.paddingTiny),
                Text('Home', style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: AppSizes.paddingTiny),
                Text(order.deliveryAddress, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSummaryCard extends StatelessWidget {
  final OrderModel order;

  const _PaymentSummaryCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return _DetailsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment summary', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSizes.paddingSmall),
          _SummaryRow(
            label: 'Subtotal',
            value: Formatters.formatCurrency(order.subtotal),
          ),
          _SummaryRow(
            label: 'Delivery fee',
            value: Formatters.formatCurrency(order.deliveryFee),
          ),
          if (order.discount > 0)
            _SummaryRow(
              label: 'Discount',
              value: '-${Formatters.formatCurrency(order.discount)}',
              valueColor: AppColors.secondaryHover,
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.paddingSmall),
            child: Divider(height: 1),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingSmall,
              vertical: AppSizes.paddingTiny,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(AppSizes.inputRadius),
            ),
            child: _SummaryRow(
              label: 'Total',
              value: Formatters.formatCurrency(order.total),
              emphasize: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onCall;

  const _DriverCard({required this.order, required this.onCall});

  @override
  Widget build(BuildContext context) {
    final hasDriver = order.driverName != null;

    return _DetailsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Driver information', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSizes.paddingSmall),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasDriver ? order.driverName! : 'Driver assignment pending',
                      style: AppTextStyles.titleMedium,
                    ),
                    const SizedBox(height: AppSizes.paddingTiny),
                    Text(
                      hasDriver
                          ? 'Your delivery partner'
                          : 'A driver will be assigned soon',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              if (onCall != null)
                FilledButton(
                  onPressed: onCall,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.call_rounded, size: AppSizes.iconSmall),
                      SizedBox(width: AppSizes.paddingTiny),
                      Text('Call driver'),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingTiny),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: emphasize
                ? AppTextStyles.titleMedium
                : AppTextStyles.caption,
          ),
          Text(
            value,
            style: emphasize
                ? AppTextStyles.titleLarge.copyWith(color: AppColors.primary)
                : AppTextStyles.body.copyWith(
                    color: valueColor ?? AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  final Widget child;

  const _DetailsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _RestaurantImage extends StatelessWidget {
  final String imageUrl;
  final double size;

  const _RestaurantImage({required this.imageUrl, required this.size});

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
