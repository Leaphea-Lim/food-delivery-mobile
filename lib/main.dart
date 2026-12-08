import 'package:material_ui/material_ui.dart';

import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/restaurant/models/restaurant_profile_screen.dart'; // new import
import 'features/restaurant/models/screens/restaurant_dashboard_screen.dart'; //new
import 'features/restaurant/models/screens/live_orders_screen.dart'; //new
import 'features/restaurant/models/screens/menu_management_screen.dart'; //new
import 'features/restaurant/models/screens/rating_screen.dart';

void main() {
  runApp(const FoodDeliveryApp());
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.welcome,
      // home: const RestaurantProfileScreen(), // test ui for profile
      // home: const RestaurantDashboardScreen(), // test dashboard
      // home: const LiveOrdersScreen(), // test liveordersscreen
      // home: const MenuManagementScreen(),
      // home: RatingScreen(),
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
