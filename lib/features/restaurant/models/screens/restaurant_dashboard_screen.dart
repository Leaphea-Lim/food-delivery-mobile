import 'package:material_ui/material_ui.dart';

// Shared styles
import 'package:food_delivery/core/constants/app_sizes.dart';
import 'package:food_delivery/constants/app_colors.dart';
import 'package:food_delivery/constants/app_text_styles.dart';

import '../dashboard_summary.dart';

class RestaurantDashboardScreen extends StatefulWidget {
  const RestaurantDashboardScreen({super.key});

  @override
  State<RestaurantDashboardScreen> createState() =>
      _RestaurantDashboardScreenState();
}

class _RestaurantDashboardScreenState extends State<RestaurantDashboardScreen> {
  final List<DashboardOrder> _orders = List.of(demoDashboardOrders);
  String _period = 'Today';
  bool _isOpen = true;

  // Sample chart heights from 0 to 1
  static const Map<String, List<double>> _chartData = {
    'Today': [0.20, 0.35, 0.40, 0.75, 0.05, 1.00, 0.40],
    'Week': [0.30, 0.50, 0.45, 0.60, 0.70, 0.90, 0.65],
    'Month': [0.40, 0.45, 0.65, 0.55, 0.80, 0.70, 0.95],
  };

  void _setStatus(int index, DashboardOrderStatus status) {
    setState(() => _orders[index] = _orders[index].withStatus(status));
  }

  void _comingSoon(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const data = demoDashboardSummary;
    const gap = SizedBox(height: AppSizes.paddingMedium);
    const smallGap = SizedBox(width: AppSizes.paddingSmall);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.surface,
        title: const Text('Dashboard', style: AppTextStyles.titleLarge),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _comingSoon('Notifications'),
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
          // Greeting and store status
          _Card(
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: AppSizes.paddingLarge,
                      backgroundColor: AppColors.primary,
                      child: Text('GG',
                          style: AppTextStyles.button
                              .copyWith(color: AppColors.textWhite)),
                    ),
                    const SizedBox(width: AppSizes.paddingMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Good Morning, ${data.restaurantName}',
                              style: AppTextStyles.titleMedium),
                          const Text("Here's your restaurant overview",
                              style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                  ],
                ),
                gap,
                Row(
                  children: [
                    Icon(Icons.circle,
                        size: AppSizes.paddingSmall,
                        color: _isOpen
                            ? AppColors.secondary
                            : AppColors.textMuted),
                    smallGap,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isOpen
                                ? 'STORE OPEN • ACCEPTING ORDERS'
                                : 'STORE PAUSED',
                            style: AppTextStyles.badge
                                .copyWith(color: AppColors.primary),
                          ),
                          const Text('Avg prep time: 14 mins',
                              style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => setState(() => _isOpen = !_isOpen),
                      child: Text(_isOpen ? 'Pause' : 'Resume'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          gap,
          Row(
            children: [
              const Expanded(
                child: Text("Today's Performance",
                    style: AppTextStyles.titleMedium),
              ),
              const Icon(Icons.sync,
                  size: AppSizes.iconSmall, color: AppColors.primary),
              Text(' LIVE',
                  style:
                      AppTextStyles.badge.copyWith(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Row(
            children: [
              Expanded(
                child: _StatTile(Icons.payments_outlined, '+14%', 'Revenue',
                    '\$${data.revenue.toStringAsFixed(2)}'),
              ),
              smallGap,
              Expanded(
                child: _StatTile(Icons.shopping_bag_outlined, '+4', 'Orders',
                    '${data.orders}'),
              ),
              smallGap,
              Expanded(
                child: _StatTile(Icons.access_time, 'Action', 'Pending',
                    '${data.pending}',
                    isAlert: true),
              ),
            ],
          ),
          gap,
          // Sales chart
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Sales Overview', style: AppTextStyles.titleMedium),
                const Text('Hourly revenue surge tracking',
                    style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.paddingSmall),
                Wrap(
                  spacing: AppSizes.paddingSmall,
                  children: [
                    for (final period in _chartData.keys)
                      ChoiceChip(
                        label: Text(period),
                        selected: _period == period,
                        onSelected: (_) => setState(() => _period = period),
                      ),
                  ],
                ),
                gap,
                if (_period == 'Today')
                  Align(
                    child: Text('● Peak: 1:00 PM (\$86)',
                        style: AppTextStyles.badge
                            .copyWith(color: AppColors.primary)),
                  ),
                SizedBox(
                  height: AppSizes.logoSize / 2,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _ChartPainter(
                      _chartData[_period]!,
                      peakIndex: _period == 'Today' ? 3 : null,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.paddingSmall),
                if (_period == 'Today')
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('8 AM', style: AppTextStyles.caption),
                      Text('11 AM', style: AppTextStyles.caption),
                      Text('1 PM (Peak)', style: AppTextStyles.caption),
                      Text('4 PM', style: AppTextStyles.caption),
                      Text('7 PM', style: AppTextStyles.caption),
                    ],
                  ),
              ],
            ),
          ),
          gap,
          const Text('Quick Actions', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSizes.paddingSmall),
          Row(
            children: [
              Expanded(
                child: _Tile(
                    Icons.add_circle_outline, 'New dish', 'Add Food',
                    onTap: () => _comingSoon('Add Food')),
              ),
              smallGap,
              Expanded(
                child: _Tile(
                    Icons.receipt_long_outlined, 'Active queue', 'View Orders',
                    onTap: () => _comingSoon('Orders')),
              ),
              smallGap,
              Expanded(
                child: _Tile(Icons.menu_book_outlined,
                    '${data.menuItems} Items', 'Manage Menu',
                    onTap: () => _comingSoon('Menu Management')),
              ),
            ],
          ),
          gap,
          Row(
            children: [
              Expanded(
                child: Text('Recent Orders (${data.recentCount})',
                    style: AppTextStyles.titleMedium),
              ),
              TextButton(
                onPressed: () => _comingSoon('All orders'),
                child: Text('See All (${data.recentCount}) ›'),
              ),
            ],
          ),
          // TODO: replace _OrderTile with the shared OrderCard and StatusBadge
          for (var i = 0; i < _orders.length; i++) ...[
            _OrderTile(
              order: _orders[i],
              onStatus: (status) => _setStatus(i, status),
            ),
            const SizedBox(height: AppSizes.paddingSmall),
          ],
        ],
      ),
      // TODO: use the team's shared bottom bar if there is one
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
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

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.value, {this.onTap});

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _Card(
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: AppSizes.paddingTiny),
            FittedBox(child: Text(value, style: AppTextStyles.titleMedium)),
            FittedBox(child: Text(label, style: AppTextStyles.caption)),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.icon, this.badge, this.label, this.value,
      {this.isAlert = false});

  final IconData icon;
  final String badge;
  final String label;
  final String value;
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            child: Row(
              children: [
                Icon(icon, size: AppSizes.iconSmall, color: AppColors.primary),
                const SizedBox(width: AppSizes.paddingSmall),
                Text(
                  badge,
                  style: AppTextStyles.badge.copyWith(
                    color: isAlert ? AppColors.error : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Text(label, style: AppTextStyles.caption),
          FittedBox(child: Text(value, style: AppTextStyles.titleMedium)),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.onStatus});

  final DashboardOrder order;
  final ValueChanged<DashboardOrderStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (order.status) {
      DashboardOrderStatus.newOrder => (
          'NEW',
          AppColors.statusPending,
          AppColors.statusPendingBg
        ),
      DashboardOrderStatus.preparing => (
          'PREPARING',
          AppColors.statusPreparing,
          AppColors.statusPreparingBg
        ),
      DashboardOrderStatus.ready => (
          'READY',
          AppColors.statusCompleted,
          AppColors.statusCompletedBg
        ),
      DashboardOrderStatus.rejected => (
          'REJECTED',
          AppColors.statusCancelled,
          AppColors.statusCancelledBg
        ),
    };

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${order.id} • ${order.time}',
                    style: AppTextStyles.caption),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingSmall,
                  vertical: AppSizes.paddingTiny,
                ),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppSizes.badgeRadius),
                ),
                child: Text(label,
                    style: AppTextStyles.badge.copyWith(color: color)),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          Row(
            children: [
              ClipOval(
                child: Image.asset(
                  order.imagePath,
                  width: AppSizes.buttonHeightSmall,
                  height: AppSizes.buttonHeightSmall,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.fastfood_outlined,
                        color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.customer, style: AppTextStyles.titleMedium),
                    Text(order.items, style: AppTextStyles.caption),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('\$${order.total.toStringAsFixed(2)}',
                      style: AppTextStyles.titleMedium),
                  Text(order.payment, style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
          if (order.status == DashboardOrderStatus.newOrder) ...[
            const SizedBox(height: AppSizes.paddingSmall),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onStatus(DashboardOrderStatus.rejected),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingSmall),
                Expanded(
                  child: FilledButton(
                    onPressed: () => onStatus(DashboardOrderStatus.preparing),
                    child: const Text('Accept (15m)'),
                  ),
                ),
              ],
            ),
          ],
          if (order.status == DashboardOrderStatus.preparing) ...[
            const SizedBox(height: AppSizes.paddingSmall),
            Row(
              children: [
                const Icon(Icons.timer_outlined,
                    size: AppSizes.iconSmall, color: AppColors.primary),
                const SizedBox(width: AppSizes.paddingTiny),
                Expanded(
                  child: Text('Ready in 12m',
                      style: AppTextStyles.badge
                          .copyWith(color: AppColors.primary)),
                ),
                FilledButton(
                  onPressed: () => onStatus(DashboardOrderStatus.ready),
                  child: const Text('Mark Ready'),
                ),
              ],
            ),
          ],
          if (order.status == DashboardOrderStatus.ready) ...[
            const SizedBox(height: AppSizes.paddingSmall),
            Row(
              children: [
                const Icon(Icons.delivery_dining,
                    size: AppSizes.iconSmall, color: AppColors.primary),
                const SizedBox(width: AppSizes.paddingTiny),
                const Expanded(
                  child: Text('Driver Assigned • Alex R. (2m away)',
                      style: AppTextStyles.caption),
                ),
                IconButton(
                  tooltip: 'More',
                  onPressed: () {},
                  icon: const Icon(Icons.more_horiz),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter(this.values, {this.peakIndex});

  final List<double> values;
  final int? peakIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / (values.length - 1);
    double y(int i) => size.height * (1 - values[i] * 0.9);

    final line = Path()..moveTo(0, y(0));
    for (var i = 1; i < values.length; i++) {
      final middle = step * (i - 0.5);
      line.cubicTo(middle, y(i - 1), middle, y(i), step * i, y(i));
    }

    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(area, Paint()..color = AppColors.primaryLight);
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final peak = peakIndex;
    if (peak != null) {
      canvas.drawCircle(
        Offset(step * peak, y(peak)),
        AppSizes.paddingTiny,
        Paint()..color = AppColors.primary,
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter oldDelegate) => oldDelegate.values != values;
}