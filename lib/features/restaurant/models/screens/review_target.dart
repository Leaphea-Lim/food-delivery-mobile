class ReviewTarget {
  final String orderId;
  final String restaurantName;
  final String driverName;

  const ReviewTarget({
    required this.orderId,
    required this.restaurantName,
    required this.driverName,
  });
}

// Sample data
const demoReviewTarget = ReviewTarget(
  orderId: '#ORD-4819',
  restaurantName: 'Green Garden',
  driverName: 'Alex R.',
);