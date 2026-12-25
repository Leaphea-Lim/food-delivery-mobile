/// Static data models used by the customer Food Details screen.
class FoodDetailData {
  final String name;
  final String restaurantName;
  final String imageUrl;
  final String description;
  final String deliveryTime;
  final double basePrice;
  final double rating;
  final List<FoodOption> sizes;
  final List<FoodOption> toppings;
  final List<FoodOption> sideDishes;
  final List<FoodOption> drinks;
  final List<String> spiceLevels;

  const FoodDetailData({
    required this.name,
    required this.restaurantName,
    required this.imageUrl,
    required this.description,
    required this.deliveryTime,
    required this.basePrice,
    required this.rating,
    required this.sizes,
    required this.toppings,
    required this.sideDishes,
    required this.drinks,
    required this.spiceLevels,
  });
}

class FoodOption {
  final String name;
  final double price;

  const FoodOption({
    required this.name,
    this.price = 0,
  });
}

class FoodDetailMockData {
  FoodDetailMockData._();

  static const classicBeefBurger = FoodDetailData(
    name: 'Classic Beef Burger',
    restaurantName: 'Rose Garden Restaurant',
    imageUrl:
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=1200',
    description:
        'Juicy grilled beef, melted cheddar, crisp lettuce, tomato and house sauce in a toasted sesame bun.',
    deliveryTime: '20 min',
    basePrice: 12,
    rating: 4.7,
    sizes: [
      FoodOption(name: 'Regular'),
      FoodOption(name: 'Large', price: 2.5),
    ],
    toppings: [
      FoodOption(name: 'Extra cheese', price: 1.5),
      FoodOption(name: 'Extra beef patty', price: 3),
    ],
    sideDishes: [
      FoodOption(name: 'French fries', price: 2.99),
    ],
    drinks: [
      FoodOption(name: 'Soft drink', price: 1.99),
    ],
    spiceLevels: ['Mild', 'Medium', 'Spicy'],
  );
}
