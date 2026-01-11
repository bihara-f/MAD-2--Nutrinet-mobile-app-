import 'package:flutter_test/flutter_test.dart';
import 'package:signup_app/services/device_capabilities_service.dart';

/// Device Capabilities Tests
///
/// This tests mobile device capabilities requirement (20 marks):
/// - Network connectivity
/// - Battery status
/// - GPS/Location services
/// - Sensors (Accelerometer, Gyroscope)
void main() {
  group('Device Capabilities Service Tests', () {
    late DeviceCapabilitiesService deviceService;

    setUp(() {
      deviceService = DeviceCapabilitiesService();
    });

    test('Battery level can be retrieved', () async {
      final batteryLevel = await deviceService.getBatteryLevel();
      expect(batteryLevel, isNotNull);
      expect(batteryLevel, isA<String>());
    });

    test('Network connectivity can be checked', () async {
      final isConnected = await deviceService.checkConnectivity();
      expect(isConnected, isA<bool>());
    });

    test('Battery state stream is available', () {
      expect(deviceService.batteryStateStream, isNotNull);
    });

    test('Connectivity stream is available', () {
      expect(deviceService.connectivityStream, isNotNull);
    });

    test('Accelerometer stream is available', () {
      expect(deviceService.accelerometerStream, isNotNull);
    });

    test('Gyroscope stream is available', () {
      expect(deviceService.gyroscopeStream, isNotNull);
    });

    test('Location service can be accessed', () async {
      // This will fail if permissions not granted, which is expected in test environment
      final location = await deviceService.getCurrentLocation();
      expect(location, isNotNull);
      expect(location, isA<String>());
    });
  });

  group('Device Capabilities Integration', () {
    test('Multiple capabilities can be accessed simultaneously', () async {
      final service = DeviceCapabilitiesService();

      final batteryLevel = await service.getBatteryLevel();
      final isConnected = await service.checkConnectivity();

      expect(batteryLevel, isNotNull);
      expect(isConnected, isNotNull);
    });
  });
}
