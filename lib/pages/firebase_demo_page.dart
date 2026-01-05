import 'package:flutter/material.dart';
import '../services/sync_service.dart';
import '../services/firebase_rtdb_service.dart';
import '../database/package_repository.dart';
import '../database/diet_plan_repository.dart';
import 'firebase_diet_plans_page.dart';
import 'firebase_packages_page.dart';
import 'auth_login_page.dart';

class FirebaseDemoPage extends StatefulWidget {
  const FirebaseDemoPage({Key? key}) : super(key: key);

  @override
  State<FirebaseDemoPage> createState() => _FirebaseDemoPageState();
}

class _FirebaseDemoPageState extends State<FirebaseDemoPage> {
  final SyncService _syncService = SyncService();
  final FirebaseRTDBService _firebaseService = FirebaseRTDBService();
  final PackageRepository _packageRepo = PackageRepository();
  final DietPlanRepository _dietPlanRepo = DietPlanRepository();

  bool _isSyncing = false;
  String _statusMessage = 'Ready to sync';
  List<Map<String, dynamic>> _firebaseDietPlans = [];
  List<Map<String, dynamic>> _firebasePackages = [];

  @override
  void initState() {
    super.initState();
    _listenToFirebaseData();
    _testFirebaseWrite(); // Test Firebase write on init
  }

  // STEP 3: Test writing data to Firebase
  Future<void> _testFirebaseWrite() async {
    try {
      // Write a test diet plan to Firebase
      await _firebaseService.addDietPlan({
        "name": "Keto Diet (Test)",
        "calories": 1500,
        "price": 3200,
        "timestamp": DateTime.now().toIso8601String(),
      });

      print('✅ Firebase Write Test: Successfully wrote test data to Firebase!');

      setState(() {
        _statusMessage = 'Firebase connected! ✅ Test data written successfully';
      });
    } catch (e) {
      print('❌ Firebase Write Test Failed: $e');
      setState(() {
        _statusMessage = 'Firebase write failed: $e';
      });
    }
  }

  void _listenToFirebaseData() {
    // Listen to diet plans changes
    _syncService.watchFirebaseDietPlans().listen((plans) {
      setState(() {
        _firebaseDietPlans = plans;
      });
    });

    // Listen to packages changes
    _syncService.watchFirebasePackages().listen((packages) {
      setState(() {
        _firebasePackages = packages;
      });
    });
  }

  Future<void> _performFirebaseSync() async {
    setState(() {
      _isSyncing = true;
      _statusMessage = 'Syncing to Firebase...';
    });

    try {
      final result = await _syncService.performFirebaseSync();

      setState(() {
        _isSyncing = false;
        if (result['success'] == true) {
          _statusMessage =
              'Sync completed! ✅\n'
              'Diet Plans: ${result['diet_plans']['count'] ?? 0}\n'
              'Packages: ${result['packages']['count'] ?? 0}';
        } else {
          _statusMessage = 'Sync failed: ${result['message']}';
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_statusMessage),
          backgroundColor:
              result['success'] == true ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      setState(() {
        _isSyncing = false;
        _statusMessage = 'Error: $e';
      });
    }
  }

  Future<void> _addTestDietPlan() async {
    try {
      final plan = {
        'name': 'Test Plan ${DateTime.now().millisecondsSinceEpoch}',
        'description': 'Created from Firebase Demo',
        'calories': 2000,
        'price': 29.99,
        'duration': 7,
      };

      await _firebaseService.addDietPlan(plan);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diet plan added to Firebase! ✅')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _addTestPackage() async {
    try {
      final package = {
        'title': 'Test Package ${DateTime.now().millisecondsSinceEpoch}',
        'description': 'Created from Firebase Demo',
        'duration': '30 days',
        'price': 49.99,
      };

      await _firebaseService.addPackage(package);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Package added to Firebase! ✅')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase RTDB Demo'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_sync, size: 48, color: Colors.blue),
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Sync Buttons
            ElevatedButton.icon(
              onPressed: _isSyncing ? null : _performFirebaseSync,
              icon:
                  _isSyncing
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : const Icon(Icons.sync),
              label: Text(_isSyncing ? 'Syncing...' : 'Sync SQLite → Firebase'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 8),

            ElevatedButton.icon(
              onPressed: _addTestDietPlan,
              icon: const Icon(Icons.add),
              label: const Text('Add Test Diet Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            ElevatedButton.icon(
              onPressed: _addTestPackage,
              icon: const Icon(Icons.add),
              label: const Text('Add Test Package'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // Real-time View Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FirebaseDietPlansPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text('View Diet Plans'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[700],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FirebasePackagesPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text('View Packages'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[700],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Firebase Authentication Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              icon: const Icon(Icons.security),
              label: const Text('Firebase Authentication'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // Firebase Diet Plans
            _buildFirebaseSection(
              title: 'Firebase Diet Plans (${_firebaseDietPlans.length})',
              icon: Icons.restaurant_menu,
              color: Colors.orange,
              items: _firebaseDietPlans,
            ),
            const SizedBox(height: 16),

            // Firebase Packages
            _buildFirebaseSection(
              title: 'Firebase Packages (${_firebasePackages.length})',
              icon: Icons.card_membership,
              color: Colors.purple,
              items: _firebasePackages,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirebaseSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Map<String, dynamic>> items,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(+
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            items.isEmpty
                ? const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('No data in Firebase yet'),
                )
                : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      dense: true,
                      title: Text(
                        item['name']?.toString() ??
                            item['title']?.toString() ??
                            'Item ${index + 1}',
                      ),
                      subtitle: Text(
                        'ID: ${item['id']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing:
                          item['price'] != null
                              ? Text(
                                '\$${item['price']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              )
                              : null,
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }
}
