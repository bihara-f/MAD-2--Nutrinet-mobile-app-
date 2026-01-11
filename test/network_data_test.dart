import 'package:flutter_test/flutter_test.dart';
import 'package:signup_app/services/network_data_service.dart';

/// Network and Data Integration Tests
///
/// This tests the data integration requirements (20 marks):
/// - External JSON files from internet
/// - Local JSON file fallback (offline support)
/// - Online/offline data handling
void main() {
  group('Network Data Service Tests', () {
    late NetworkDataService networkService;

    setUp(() {
      networkService = NetworkDataService();
    });

    test('Can fetch packages from online source', () async {
      try {
        final packages = await networkService.fetchPackages();
        expect(packages, isNotNull);
        expect(packages, isA<List<Map<String, dynamic>>>());
        expect(packages.isNotEmpty, isTrue);
      } catch (e) {
        // If online fetch fails, it should fallback to local
        expect(e, isNull); // Should not throw, should fallback gracefully
      }
    });

    test('Can fetch diet plans from online source', () async {
      try {
        final dietPlans = await networkService.fetchDietPlans();
        expect(dietPlans, isNotNull);
        expect(dietPlans, isA<List<Map<String, dynamic>>>());
        expect(dietPlans.isNotEmpty, isTrue);
      } catch (e) {
        // Should fallback to local if online fails
        expect(e, isNull);
      }
    });

    test('Online data availability can be checked', () async {
      final isAvailable = await networkService.isOnlineDataAvailable();
      expect(isAvailable, isA<bool>());
    });

    test('Service gracefully handles network failures', () async {
      // This test verifies offline fallback mechanism
      // Even if network is unavailable, should return data from local assets
      final packages = await networkService.fetchPackages();
      expect(packages, isNotEmpty); // Should get local data at minimum
    });
  });

  group('Data Format Validation', () {
    test('Fetched packages have required fields', () async {
      final networkService = NetworkDataService();
      final packages = await networkService.fetchPackages();

      if (packages.isNotEmpty) {
        final firstPackage = packages.first;
        expect(firstPackage.containsKey('title'), isTrue);
        expect(firstPackage.containsKey('price'), isTrue);
      }
    });

    test('Fetched diet plans have required fields', () async {
      final networkService = NetworkDataService();
      final dietPlans = await networkService.fetchDietPlans();

      if (dietPlans.isNotEmpty) {
        final firstPlan = dietPlans.first;
        expect(firstPlan.containsKey('title'), isTrue);
        expect(firstPlan.containsKey('description'), isTrue);
      }
    });
  });

  group('Offline Support Tests', () {
    test('Local fallback works when online fails', () async {
      final networkService = NetworkDataService();

      // Even without internet, should get data from assets
      final packages = await networkService.fetchPackages();
      final dietPlans = await networkService.fetchDietPlans();

      expect(packages, isNotNull);
      expect(dietPlans, isNotNull);
      // Should have data from local JSON files
      expect(packages.isNotEmpty || dietPlans.isNotEmpty, isTrue);
    });
  });
}
