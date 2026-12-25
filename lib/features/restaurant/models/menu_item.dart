class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imagePath;
  final bool isAvailable;
  final String highlight;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.imagePath = '',
    this.isAvailable = true,
    this.highlight = '',
  });

  MenuItem copyWith({
    String? name,
    String? description,
    double? price,
    String? category,
    String? imagePath,
    bool? isAvailable,
  }) {
    return MenuItem(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
      isAvailable: isAvailable ?? this.isAvailable,
      highlight: highlight,
    );
  }
}

const menuCategories = ['Burgers', 'Pizza', 'Drinks', 'Desserts'];

// Sample data
const demoMenuItems = [
  MenuItem(
    id: 'm1',
    highlight: '42 sold today',
    imagePath: 'assets/images/chicken_burger.png',
    name: 'Chicken Burger',
    description: 'Crispy chicken with fresh lettuce',
    price: 5.50,
    category: 'Burgers',
  ),
  MenuItem(
    id: 'm2',
    highlight: '28 sold today',
    imagePath: 'assets/images/cheese_pizza.png',
    name: 'Cheese Pizza',
    description: 'Classic pizza with mozzarella',
    price: 8.00,
    category: 'Pizza',
  ),
  MenuItem(
    id: 'm3',
    highlight: 'Chef\'s Choice Special',
    imagePath: 'assets/images/double_bacon_burger.png',
    name: 'Double Bacon Burger',
    description: 'Two beef patties with bacon',
    price: 7.20,
    category: 'Burgers',
  ),
  MenuItem(
    id: 'm4',
    highlight: 'Customer Favorite',
    imagePath: 'assets/images/matcha_parfait.png',
    name: 'Matcha Berry Parfait',
    description: 'Matcha cream with berries',
    price: 4.50,
    category: 'Desserts',
  ),
];