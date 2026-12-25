enum LiveOrderStatus { pending, confirmed, preparing, readyForPickup, rejected }

// Temporary: replace with the team's Order model.
class LiveOrder {
  final String id;
  final String customer;
  final List<String> items;
  final String note;
  final double total;
  final String time;
  final LiveOrderStatus status;
  final String? rejectReason;

  const LiveOrder({
    required this.id,
    required this.customer,
    required this.items,
    required this.note,
    required this.total,
    required this.time,
    this.status = LiveOrderStatus.pending,
    this.rejectReason,
  });

  LiveOrder copyWith({LiveOrderStatus? status, String? rejectReason}) {
    return LiveOrder(
      id: id,
      customer: customer,
      items: items,
      note: note,
      total: total,
      time: time,
      status: status ?? this.status,
      rejectReason: rejectReason ?? this.rejectReason,
    );
  }
}

// Sample data
const demoLiveOrders = [
  LiveOrder(
    id: '#ORD-1024',
    customer: 'Daniel S.',
    items: ['2x Chicken Burger', '1x French Fries', '1x Coca Cola'],
    note: 'Extra cheese, no onions',
    total: 18.50,
    time: '2m ago',
  ),
  LiveOrder(
    id: '#ORD-1023',
    customer: 'Sophia M.',
    items: ['1x Truffle Noodle', '1x Caesar Salad'],
    note: 'Less salt, please',
    total: 22.00,
    time: '8m ago',
    status: LiveOrderStatus.confirmed,
  ),
  LiveOrder(
    id: '#ORD-1021',
    customer: 'Alex Henderson',
    items: ['1x Cheese Pizza', '2x Iced Americano'],
    note: '',
    total: 14.80,
    time: '20m ago',
    status: LiveOrderStatus.readyForPickup,
  ),
];