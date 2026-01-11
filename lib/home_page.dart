import 'package:flutter/material.dart';
import 'services_page.dart';
import 'pages/package_list_page.dart';
import 'pages/diet_plan_list_page.dart';
import 'pages/orders_history_page.dart';
import 'utils/navigation_helper.dart';
import 'services/firebase_cart_service.dart';
import 'pages/profile_page.dart' as firebase_profile;
import 'widgets/network_status_banner.dart';
import 'widgets/daily_steps_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeContent(),
    const ServicesPage(),
    const PackageListPage(),
    const firebase_profile.ProfilePage(), // Profile page with camera integration
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(7, 58, 74, 1),
        title: Row(
          children: [
            Image.asset('asset/logo.png', height: 32, width: 32),
            const SizedBox(width: 8),
            const Text(
              "NutriNet",
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
          ],
        ),
        actions: [
          // Orders history button
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OrdersHistoryPage(),
                ),
              );
            },
            icon: const Icon(Icons.receipt_long, color: Colors.white),
            tooltip: 'My Orders',
          ),
          // Cart button
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: FirebaseCartService().watchCartItems(),
            builder: (context, snapshot) {
              final cartItemCount = snapshot.data?.length ?? 0;
              return Stack(
                children: [
                  IconButton(
                    onPressed: () => NavigationHelper.navigateToCart(context),
                    icon: const Icon(Icons.shopping_cart, color: Colors.white),
                    tooltip: 'View Cart',
                  ),
                  if (cartItemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          cartItemCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Network status banner (shows only when offline)
          NetworkStatusBanner(),
          // Main content
          Expanded(child: _pages[_currentIndex]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color.fromRGBO(7, 58, 74, 1),
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFFF4A019),
        unselectedItemColor: Colors.white,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 14,
        ),
        elevation: 0,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard),
            label: 'Packages',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Section
          Stack(
            children: [
              SizedBox(
                height: 400,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('asset/hero_bg.png', fit: BoxFit.cover),
                    Container(color: Colors.white.withOpacity(0.1)),
                  ],
                ),
              ),
              Container(
                height: 400,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Eat Healthy",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF4A019),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "All Week Long",
                      style: TextStyle(
                        fontSize: 28,
                        color: Color(0xFF0993A3),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DietPlanListPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF4A019),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 24,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        "Start Diet Plan",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Daily Steps Widget - Pedometer Capability
          Padding(
            padding: const EdgeInsets.all(16),
            child: const DailyStepsWidget(),
          ),
        ],
      ),
    );
  }
}
