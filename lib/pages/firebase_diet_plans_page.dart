import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

/// Real-time Diet Plans page powered by Firebase RTDB
/// Demonstrates Step 4: Read Firebase data into UI with StreamBuilder
class FirebaseDietPlansPage extends StatelessWidget {
  const FirebaseDietPlansPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Diet Plans (Real-time)'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance.ref('diet_plans').onValue,
        builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Connecting to Firebase...'),
                ],
              ),
            );
          }

          // Error state
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }

          // No data state
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No diet plans found in Firebase',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add some data from the Firebase Demo page',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Parse Firebase data
          final data = Map<String, dynamic>.from(
            snapshot.data!.snapshot.value as Map,
          );

          // Convert to list
          final dietPlans =
              data.entries.map((entry) {
                final plan = Map<String, dynamic>.from(entry.value as Map);
                plan['firebaseKey'] = entry.key;
                return plan;
              }).toList();

          // Display real-time data
          return Column(
            children: [
              // Status bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.green[100],
                child: Row(
                  children: [
                    const Icon(Icons.cloud_done, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      'Live: ${dietPlans.length} diet plans from Firebase',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.circle, color: Colors.green, size: 12),
                  ],
                ),
              ),

              // List of diet plans
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: dietPlans.length,
                  itemBuilder: (context, index) {
                    final plan = dietPlans[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          plan['name'] ?? plan['title'] ?? 'Unnamed Plan',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (plan['calories'] != null)
                              Text('Calories: ${plan['calories']}'),
                            if (plan['duration'] != null)
                              Text('Duration: ${plan['duration']}'),
                            if (plan['description'] != null)
                              Text(
                                plan['description'],
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                          ],
                        ),
                        trailing:
                            plan['price'] != null
                                ? Chip(
                                  label: Text(
                                    'Rs. ${plan['price']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  backgroundColor: Colors.green,
                                )
                                : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('This page updates automatically in real-time! ⚡'),
              duration: Duration(seconds: 2),
            ),
          );
        },
        icon: const Icon(Icons.info),
        label: const Text('Real-time'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
