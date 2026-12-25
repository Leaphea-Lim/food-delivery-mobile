class DashboardSummary {
  final String restaurantName;
  final double revenue;
  final int orders;
  final int pending;
  final int recentCount;
  final int menuItems;

  const DashboardSummary({
    required this.restaurantName,
    required this.revenue,
    required this.orders,
    required this.pending,
    required this.recentCount,
    required this.menuItems,
  });
}

enum DashboardOrderStatus { newOrder, preparing, ready, rejected }

// Temporary: replace with the team's Order model.
class DashboardOrder {
  final String id;
  final String time;
  final String customer;
  final String items;
  final double total;
  final String payment;
  final DashboardOrderStatus status;
  final String imagePath;

  const DashboardOrder({
    required this.id,
    required this.time,
    required this.customer,
    required this.items,
    required this.total,
    required this.payment,
    required this.status,
    required this.imagePath,
  });

  DashboardOrder withStatus(DashboardOrderStatus newStatus) => DashboardOrder(
        id: id,
        time: time,
        customer: customer,
        items: items,
        total: total,
        payment: payment,
        status: newStatus,
        imagePath: imagePath,
      );
}

// Sample data from the Figma screen
const demoDashboardSummary = DashboardSummary(
  restaurantName: 'Green Garden',
  revenue: 248.50,
  orders: 32,
  pending: 8,
  recentCount: 12,
  menuItems: 86,
);

const demoDashboardOrders = [
  DashboardOrder(
    id: '#ORD-4821',
    time: 'Just now',
    customer: 'Sophea Chan',
    items: '3 items • Avocado Green Bowl, Iced Matcha (x2)',
    total: 24.50,
    payment: 'Paid Online',
    status: DashboardOrderStatus.newOrder,
    imagePath: 'assets/images/order_sophea.png',
  ),
  DashboardOrder(
    id: '#ORD-4820',
    time: '6 mins ago',
    customer: 'David Miller',
    items: '2 items • Halloumi Wrap, Cold Brew',
    total: 18.00,
    payment: 'Delivery',
    status: DashboardOrderStatus.preparing,
    imagePath: 'assets/images/order_david.png',
  ),
  DashboardOrder(
    id: '#ORD-4819',
    time: '14 mins ago',
    customer: 'Elena Rostova',
    items: '4 items • Quinoa Bowl (x2), Kombucha (x2)',
    total: 36.80,
    payment: 'Prepaid',
    status: DashboardOrderStatus.ready,
    imagePath: 'assets/images/order_elena.png',
  ),
];