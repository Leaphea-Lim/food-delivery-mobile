import '../../models/restaurant_model.dart';

/// Restaurant images already used by the customer Home/Search UI.
const restaurantImageById = <String, String>{
  'rest_01':
      'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=700',
  'rest_02':
      'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=700',
  'rest_03':
      'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=700',
  'rest_04':
      'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=700',
};

String restaurantImageFor(RestaurantModel restaurant) {
  return restaurant.imageUrl ??
      restaurantImageById[restaurant.id] ??
      'https://images.unsplash.com/photo-1550547660-d9450f859349?w=700';
}
