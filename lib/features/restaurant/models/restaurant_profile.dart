class RestaurantProfile {
  final String name;
  final String address;
  final String openingHours;
  final String phone;
  final String email;

  const RestaurantProfile({
    required this.name,
    required this.address,
    required this.openingHours,
    required this.phone,
    required this.email,
  });
}

// Sample data (replace with API data later)
const demoRestaurantProfile = RestaurantProfile(
  name: 'Green Garden',
  address: 'ផ្លូវ 271, ភ្នំពេញ',
  openingHours: '07:00 - 21:00',
  phone: '012 345 678',
  email: 'hello@example.com',
);