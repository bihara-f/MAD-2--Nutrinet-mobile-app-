import 'package:firebase_database/firebase_database.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

/// **Firebase Packages Service - Real-time Package Management**
///
/// This service stores and manages packages in Firebase Realtime Database.
///
/// Features:
/// - Store packages in Firebase Database (not hardcoded)
/// - Real-time updates when packages added/removed
/// - CRUD operations visible in Firebase Console
class FirebasePackagesService {
  final DatabaseReference _packagesRef = FirebaseDatabase.instance.ref(
    'packages',
  );

  /// Initialize packages in Firebase (run once to populate database)
  Future<void> initializePackages() async {
    try {
      // Check if packages already exist
      final snapshot = await _packagesRef.get();
      if (snapshot.exists) {
        print('Packages: Already initialized in Firebase');
        return;
      }

      print('Packages: Initializing Firebase Database with packages...');

      // Load from local JSON for initial setup
      final String jsonString = await rootBundle.loadString(
        'assets/data/packages.json',
      );
      final List<dynamic> jsonData = json.decode(jsonString);

      // Upload each package to Firebase
      for (var packageData in jsonData) {
        final id = packageData['id'].toString();
        await _packagesRef.child(id).set({
          'id': packageData['id'],
          'title': packageData['title'],
          'price': packageData['price'],
          'originalPrice': packageData['originalPrice'],
          'image': packageData['image'],
          'description': packageData['description'],
          'duration': packageData['duration'],
          'category': packageData['category'],
          'rating': packageData['rating'],
          'reviews': packageData['reviews'],
          'features': packageData['features'],
          'includes': packageData['includes'],
          'suitableFor': packageData['suitableFor'],
          'savings': packageData['savings'] ?? '',
          'badge': packageData['badge'] ?? '',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
        print(
          '✅ Packages: Uploaded package ${packageData['id']} - ${packageData['title']}',
        );
      }

      print('Packages: All packages initialized in Firebase Database');
    } catch (e) {
      print('Packages: Error initializing - $e');
      rethrow;
    }
  }

  /// Watch packages in real-time (auto-updates when data changes)
  Stream<List<Map<String, dynamic>>> watchPackages() {
    print('Packages: Setting up real-time listener...');

    return _packagesRef.onValue.map((event) {
      final List<Map<String, dynamic>> packages = [];

      if (event.snapshot.exists) {
        final data = event.snapshot.value;

        if (data is List) {
          // Firebase stored as array - iterate and skip null values
          for (var item in data) {
            if (item != null && item is Map) {
              final packageData = Map<String, dynamic>.from(item as Map);
              packages.add(packageData);
            }
          }
        } else if (data is Map) {
          // Firebase stored as map - iterate over values
          data.forEach((key, value) {
            if (value != null && value is Map) {
              final packageData = Map<String, dynamic>.from(value as Map);
              packages.add(packageData);
            }
          });
        }

        // Sort by ID
        packages.sort((a, b) => (a['id'] ?? 0).compareTo(b['id'] ?? 0));

        print(
          '✅ Packages: Real-time update - ${packages.length} packages loaded',
        );
      } else {
        print('! Packages: No packages found in database');
      }

      return packages;
    });
  }

  /// Get all packages once (not real-time)
  Future<List<Map<String, dynamic>>> getAllPackages() async {
    try {
      print('Packages: Fetching from Firebase Database...');

      final snapshot = await _packagesRef.get();

      if (snapshot.exists) {
        final List<Map<String, dynamic>> packages = [];
        final data = snapshot.value;

        if (data is List) {
          // Firebase stored as array - iterate and skip null values
          for (var item in data) {
            if (item != null && item is Map) {
              final packageData = Map<String, dynamic>.from(item as Map);
              packages.add(packageData);
            }
          }
        } else if (data is Map) {
          // Firebase stored as map - iterate over values
          data.forEach((key, value) {
            if (value != null && value is Map) {
              final packageData = Map<String, dynamic>.from(value as Map);
              packages.add(packageData);
            }
          });
        }

        // Sort by ID
        packages.sort((a, b) => (a['id'] ?? 0).compareTo(b['id'] ?? 0));

        print('Packages: Loaded ${packages.length} packages from Firebase');
        return packages;
      } else {
        print('⚠️ Packages: No packages in database, initializing...');
        await initializePackages();
        return getAllPackages();
      }
    } catch (e) {
      print('Packages: Error fetching - $e');
      return [];
    }
  }

  /// Add a new package to Firebase
  Future<void> addPackage(Map<String, dynamic> packageData) async {
    try {
      final id = packageData['id'].toString();
      packageData['createdAt'] = DateTime.now().toIso8601String();
      packageData['updatedAt'] = DateTime.now().toIso8601String();

      await _packagesRef.child(id).set(packageData);
      print('✅ Packages: Added package $id - ${packageData['title']}');
    } catch (e) {
      print('Packages: Error adding package - $e');
      rethrow;
    }
  }

  /// Update existing package
  Future<void> updatePackage(String id, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = DateTime.now().toIso8601String();
      await _packagesRef.child(id).update(updates);
      print('Packages: Updated package $id');
    } catch (e) {
      print('Packages: Error updating package - $e');
      rethrow;
    }
  }

  /// Delete a package
  Future<void> deletePackage(String id) async {
    try {
      await _packagesRef.child(id).remove();
      print('Packages: Deleted package $id');
    } catch (e) {
      print('Packages: Error deleting package - $e');
      rethrow;
    }
  }

  /// Get single package by ID
  Future<Map<String, dynamic>?> getPackage(String id) async {
    try {
      final snapshot = await _packagesRef.child(id).get();

      if (snapshot.exists) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }
      return null;
    } catch (e) {
      print('Packages: Error fetching package $id - $e');
      return null;
    }
  }
}
