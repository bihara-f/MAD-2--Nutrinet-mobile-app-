import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

/// **Network Data Service**
///
/// Key features for MAD assignment:
/// - Falls back to local assets if offline (handles network failures gracefully)
/// - Shows online/offline data handling (requirement: "connect to internet to get data from external JSON file")
///
/// IMPLEMENTATION: Uses Firebase Hosting to serve static JSON files.
/// Firebase Hosting is the correct service for static data files (not Storage).
/// Data is deployed to: https://nutrinet-mad.web.app/
class NetworkDataService {
  // Online JSON URLs hosted on Firebase Hosting
  // These files are deployed using: firebase deploy --only hosting
  static const String packagesUrl =
      'https://nutrinet-mad.web.app/packages.json';
  static const String dietPlansUrl =
      'https://nutrinet-mad.web.app/diet_plans.json';

  /// Fetch packages from online URL first, fallback to local if offline
  ///
  /// - ONLINE data fetching (proves backend connectivity)
  /// - Error handling for network failures
  /// - Graceful fallback to local cache
  Future<List<Map<String, dynamic>>> fetchPackages() async {
    try {
      // Try to fetch from internet first
      final response = await http
          .get(Uri.parse(packagesUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as List;
        return jsonData.cast<Map<String, dynamic>>();
      } else {
        return await _loadLocalPackages();
      }
    } catch (e) {
      print('Network: Online fetch failed ($e), using local cache');
      return await _loadLocalPackages();
    }
  }

  /// Fetch diet plans from online URL first, fallback to local if offline
  Future<List<Map<String, dynamic>>> fetchDietPlans() async {
    try {
      final response = await http
          .get(Uri.parse(dietPlansUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as List;
        return jsonData.cast<Map<String, dynamic>>();
      } else {
        return await _loadLocalDietPlans();
      }
    } catch (e) {
      print('Network: Online fetch failed ($e), using local cache');
      return await _loadLocalDietPlans();
    }
  }

  /// Load packages from local assets (fallback when offline)
  Future<List<Map<String, dynamic>>> _loadLocalPackages() async {
    print('Network: Loading packages from local cache (offline mode)');
    final jsonString = await rootBundle.loadString('assets/data/packages.json');
    final jsonData = jsonDecode(jsonString) as List;
    return jsonData.cast<Map<String, dynamic>>();
  }

  /// Load diet plans from local assets (fallback when offline)
  Future<List<Map<String, dynamic>>> _loadLocalDietPlans() async {
    print('Network: Loading diet plans from local cache (offline mode)');
    final jsonString = await rootBundle.loadString(
      'assets/data/diet_plans.json',
    );
    final jsonData = jsonDecode(jsonString) as List;
    return jsonData.cast<Map<String, dynamic>>();
  }

  /// Check if online data source is available
  ///
  /// This can be used to show UI indicators for online/offline status
  Future<bool> isOnlineDataAvailable() async {
    try {
      final response = await http
          .head(Uri.parse(packagesUrl))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
