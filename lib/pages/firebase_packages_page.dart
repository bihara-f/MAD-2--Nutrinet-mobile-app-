import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

/// Real-time Packages page powered by Firebase RTDB
/// Demonstrates real-time data sync with StreamBuilder
class FirebasePackagesPage extends StatelessWidget {
  const FirebasePackagesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Packages (Real-time)'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder(
        stream: FirebaseDatabase.instance.ref('packages').onValue,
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
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No packages found in Firebase',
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
          final packages =
              data.entries.map((entry) {
                final pkg = Map<String, dynamic>.from(entry.value as Map);
                pkg['firebaseKey'] = entry.key;
                return pkg;
              }).toList();

          // Display real-time data
          return Column(
            children: [
              // Status bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.purple[100],
                child: Row(
                  children: [
                    const Icon(Icons.cloud_done, color: Colors.purple),
                    const SizedBox(width: 8),
                    Text(
                      'Live: ${packages.length} packages from Firebase',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.circle, color: Colors.purple, size: 12),
                  ],
                ),
              ),

              // List of packages
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: packages.length,
                  itemBuilder: (context, index) {
                    final package = packages[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple,
                          radius: 28,
                          child: Icon(
                            Icons.card_membership,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        title: Text(
                          package['title'] ?? 'Unnamed Package',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            if (package['duration'] != null)
                              Row(
                                children: [
                                  const Icon(Icons.schedule, size: 16),
                                  const SizedBox(width: 4),
                                  Text('Duration: ${package['duration']}'),
                                ],
                              ),
                            if (package['description'] != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                package['description'],
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ],
                        ),
                        trailing:
                            package['price'] != null
                                ? Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Rs. ${package['price']}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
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
        backgroundColor: Colors.purple,
      ),
    );
  }
}
