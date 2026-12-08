import 'package:material_ui/material_ui.dart';

// Shared styles
import 'package:food_delivery/core/constants/app_sizes.dart';
import 'package:food_delivery/constants/app_colors.dart';
import 'package:food_delivery/constants/app_text_styles.dart';

import '../live_order.dart';

const _rejectReasons = ['Out of stock', 'Kitchen too busy', 'Restaurant closing'];

String _statusLabel(LiveOrderStatus status) => switch (status) {
      LiveOrderStatus.pending => 'Pending',
      LiveOrderStatus.confirmed => 'Confirmed',
      LiveOrderStatus.preparing => 'Preparing',
      LiveOrderStatus.readyForPickup => 'Ready for Pickup',
      LiveOrderStatus.rejected => 'Rejected',
    };

class LiveOrdersScreen extends StatefulWidget {
  const LiveOrdersScreen({super.key});

  @override
  State<LiveOrdersScreen> createState() => _LiveOrdersScreenState();
}

class _LiveOrdersScreenState extends State<LiveOrdersScreen> {
  final List<LiveOrder> _orders = List.of(demoLiveOrders);

  void _update(String id, LiveOrderStatus status, {String? reason}) {
    setState(() {
      final index = _orders.indexWhere((order) => order.id == id);
      _orders[index] =
          _orders[index].copyWith(status: status, rejectReason: reason);
    });
  }

  Future<void> _reject(LiveOrder order) async {
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSizes.paddingMedium),
              child: Text('Why are you rejecting this order?',
                  style: AppTextStyles.titleMedium),
            ),
            for (final reason in _rejectReasons)
              ListTile(
                title: Text(reason, style: AppTextStyles.body),
                onTap: () => Navigator.pop(sheetContext, reason),
              ),
          ],
        ),
      ),
    );
    if (reason == null || !mounted) return;
    _update(order.id, LiveOrderStatus.rejected, reason: reason);
  }

  Future<void> _changeStatus(LiveOrder order) async {
    final next = order.status == LiveOrderStatus.confirmed
        ? LiveOrderStatus.preparing
        : LiveOrderStatus.readyForPickup;
    const steps = [
      LiveOrderStatus.confirmed,
      LiveOrderStatus.preparing,
      LiveOrderStatus.readyForPickup,
    ];

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Order ${order.id}', style: AppTextStyles.titleMedium),
              for (final step in steps)
                ListTile(
                  leading: Icon(
                    step.index <= order.status.index
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: AppColors.primary,
                  ),
                  title: Text(_statusLabel(step), style: AppTextStyles.body),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                child: Text('Mark as ${_statusLabel(next)}'),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    _update(order.id, next);
  }

  Widget _list(Set<LiveOrderStatus> statuses) {
    final orders =
        _orders.where((order) => statuses.contains(order.status)).toList();
    if (orders.isEmpty) {
      return const Center(
        child: Text('No orders here yet', style: AppTextStyles.subtitle),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      itemCount: orders.length,
      separatorBuilder: (_, _) =>
          const SizedBox(height: AppSizes.paddingSmall),
      itemBuilder: (_, index) {
        final order = orders[index];
        // TODO: replace with the shared OrderCard and StatusBadge
        return _LiveOrderTile(
          order: order,
          onAccept: () => _update(order.id, LiveOrderStatus.confirmed),
          onReject: () => _reject(order),
          onChangeStatus: () => _changeStatus(order),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          title: const Text('Orders', style: AppTextStyles.titleLarge),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'New'),
              Tab(text: 'Active'),
              Tab(text: 'Ready'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _list({LiveOrderStatus.pending}),
            _list({LiveOrderStatus.confirmed, LiveOrderStatus.preparing}),
            _list({LiveOrderStatus.readyForPickup}),
            _list({LiveOrderStatus.rejected}),
          ],
        ),
      ),
    );
  }
}

class _LiveOrderTile extends StatelessWidget {
  const _LiveOrderTile({
    required this.order,
    required this.onAccept,
    required this.onReject,
    required this.onChangeStatus,
  });

  final LiveOrder order;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onChangeStatus;

  @override
  Widget build(BuildContext context) {
    final canChange = order.status == LiveOrderStatus.confirmed ||
        order.status == LiveOrderStatus.preparing;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${order.id} • ${order.time}',
                    style: AppTextStyles.caption),
              ),
              Text(
                _statusLabel(order.status),
                style: AppTextStyles.badge.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          Text(order.customer, style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSizes.paddingSmall),
          for (final item in order.items)
            Text(item, style: AppTextStyles.body),
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: AppSizes.paddingSmall),
            Text('Note: ${order.note}', style: AppTextStyles.caption),
          ],
          if (order.rejectReason != null)
            Text(
              'Reason: ${order.rejectReason}',
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          const SizedBox(height: AppSizes.paddingSmall),
          Text('Total: \$${order.total.toStringAsFixed(2)}',
              style: AppTextStyles.titleMedium),
          if (order.status == LiveOrderStatus.pending) ...[
            const SizedBox(height: AppSizes.paddingSmall),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingSmall),
                Expanded(
                  child: FilledButton(
                    onPressed: onAccept,
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
          if (canChange) ...[
            const SizedBox(height: AppSizes.paddingSmall),
            FilledButton(
              onPressed: onChangeStatus,
              child: const Text('Update status'),
            ),
          ],
        ],
      ),
    );
  }
}