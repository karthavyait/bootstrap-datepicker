import 'package:flutter/material.dart';
import 'package:viveka_anubhuti/screens/admin/admin_dashboard_screen.dart';
import 'package:viveka_anubhuti/screens/admin/admin_login_screen.dart';
import 'package:viveka_anubhuti/screens/visitor/visitor_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VivekaAnubhutiApp());
}

class VivekaAnubhutiApp extends StatelessWidget {
  const VivekaAnubhutiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Viveka Anubhuti',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B4F4F)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F1EA),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isAdminUnlocked = false;
  final ValueNotifier<int> _refreshNotifier = ValueNotifier(0);

  void _handleAdminUnlocked() {
    setState(() {
      _isAdminUnlocked = true;
    });
  }

  void _handleAdminLocked() {
    setState(() {
      _isAdminUnlocked = false;
    });
  }

  void _handleDataChanged() {
    _refreshNotifier.value++;
  }

  @override
  void dispose() {
    _refreshNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      VisitorHomeScreen(refreshListenable: _refreshNotifier),
      _isAdminUnlocked
          ? AdminDashboardScreen(
              onLock: _handleAdminLocked,
              onDataChanged: _handleDataChanged,
            )
          : AdminLoginScreen(onUnlocked: _handleAdminUnlocked),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Viveka Anubhuti'),
        centerTitle: true,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.museum), label: 'Visitor'),
          NavigationDestination(icon: Icon(Icons.lock), label: 'Admin'),
        ],
      ),
    );
  }
}
