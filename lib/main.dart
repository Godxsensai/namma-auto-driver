import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/earnings_screen.dart';
import 'screens/home_screen.dart';
import 'services/ride_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NammaAutoDriverApp());
}

class NammaAutoDriverApp extends StatefulWidget {
  const NammaAutoDriverApp({super.key});

  @override
  State<NammaAutoDriverApp> createState() => _NammaAutoDriverAppState();
}

class _NammaAutoDriverAppState extends State<NammaAutoDriverApp> {
  final RideController _controller = RideController();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.initLocation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Namma Auto Driver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            HomeScreen(controller: _controller),
            EarningsScreen(controller: _controller),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) => setState(() => _selectedIndex = i),
          backgroundColor: AppTheme.surfaceDark,
          selectedItemColor: AppTheme.neonYellow,
          unselectedItemColor: AppTheme.textSecondary,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              activeIcon: Icon(Icons.map),
              label: 'Drive',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet),
              label: 'Earnings',
            ),
          ],
        ),
      ),
    );
  }
}
