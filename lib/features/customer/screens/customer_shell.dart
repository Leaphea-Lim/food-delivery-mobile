import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import 'account/account_profile_screen.dart';
import 'order/orders_screen.dart';

/// Persistent customer tab shell. Each tab is created once and kept alive.
class CustomerShell extends StatefulWidget {
  final Widget homeScreen;
  final Widget searchScreen;

  const CustomerShell({
    super.key,
    required this.homeScreen,
    required this.searchScreen,
  });

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _selectedIndex = 0;
  late final List<Widget?> _pages;

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.restaurant_menu, 'Food'),
    (Icons.search, 'Search'),
    (Icons.receipt_long, 'Order'),
    (Icons.person_outline, 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    _pages = List<Widget?>.filled(_items.length, null);
    _pages[0] = widget.homeScreen;
    _pages[2] = widget.searchScreen;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          for (var index = 0; index < _items.length; index++)
            _buildTab(index),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index == _selectedIndex) return;
          _pages[index] ??= _createPage(index);
          setState(() => _selectedIndex = index);
        },
        destinations: _items
            .map(
              (item) =>
                  NavigationDestination(icon: Icon(item.$1), label: item.$2),
            )
            .toList(),
      ),
    );
  }

  Widget _createPage(int index) {
    switch (index) {
      case 0:
        return widget.homeScreen;
      case 2:
        return widget.searchScreen;
      case 1:
        return const _CustomerTabPlaceholder(title: 'Food');
      case 3:
        return const OrdersScreen();
      case 4:
        return const AccountProfileScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTab(int index) {
    final isActive = _selectedIndex == index;
    return TickerMode(
      enabled: isActive,
      child: Offstage(
        offstage: !isActive,
        child: _pages[index] ?? const SizedBox.shrink(),
      ),
    );
  }
}

class _CustomerTabPlaceholder extends StatelessWidget {
  final String title;

  const _CustomerTabPlaceholder({required this.title});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: Text(
          '$title screen will be connected later.',
          style: AppTextStyles.subtitle,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
