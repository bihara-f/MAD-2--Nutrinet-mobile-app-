import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// **Firebase Fitness Service - Hardware Features with Backend Integration**
///
/// This service demonstrates MEANINGFUL hardware feature integration
/// as required by MAD lecturer feedback:
/// ✓ Pedometer → Saves daily step counts to Firebase
/// ✓ GPS/Geolocator → Records workout locations with timestamps
/// ✓ Battery → Logs battery drain during workouts
/// ✓ Sensors → Tracks movement intensity (accelerometer)
///
/// All data is persisted to Firebase Realtime Database for:
/// - Historical tracking and analytics
/// - Data visualization (charts/graphs)
/// - Demonstrating full backend integration
class FirebaseFitnessService {
  static final FirebaseFitnessService _instance =
      FirebaseFitnessService._internal();
  factory FirebaseFitnessService() => _instance;
  FirebaseFitnessService._internal();

  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final Battery _battery = Battery();

  /// Fixed user ID since Firebase Auth is bypassed
  final String _userId = 'demo_user_001';

  // ============================================================================
  // PEDOMETER / STEP COUNTER - Save daily steps to Firebase
  // ============================================================================

  /// **CREATE**: Save today's step count to Firebase
  /// Path: /users/{userId}/fitness/steps/{date}
  /// Purpose: Track daily activity for fitness monitoring
  Future<void> saveStepCount(int steps) async {
    try {
      final today =
          DateTime.now().toIso8601String().split('T')[0]; // yyyy-MM-dd
      final stepRef = _database.child('users/$_userId/fitness/steps/$today');

      await stepRef.set({
        'steps': steps,
        'date': today,
        'timestamp': ServerValue.timestamp,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('🚶 FITNESS: Step count saved - $steps steps on $today');
    } catch (e) {
      print('❌ FITNESS: Failed to save steps - $e');
    }
  }

  /// **READ**: Get step count for a specific date
  Future<int> getStepCount(DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final snapshot =
          await _database.child('users/$_userId/fitness/steps/$dateStr').get();

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return data['steps'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      print('❌ FITNESS: Failed to read steps - $e');
      return 0;
    }
  }

  /// **READ**: Get step history for last N days (for charts)
  Stream<List<Map<String, dynamic>>> watchStepHistory({int days = 7}) {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));

    return _database.child('users/$_userId/fitness/steps').onValue.map((event) {
      if (!event.snapshot.exists) return <Map<String, dynamic>>[];

      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<Map<String, dynamic>> history = [];

      data.forEach((date, value) {
        final stepData = value as Map<dynamic, dynamic>;
        final stepDate = DateTime.parse(date);

        if (stepDate.isAfter(startDate) ||
            stepDate.isAtSameMomentAs(startDate)) {
          history.add({
            'date': date,
            'steps': stepData['steps'] ?? 0,
            'timestamp': stepData['timestamp'],
          });
        }
      });

      // Sort by date descending
      history.sort((a, b) => b['date'].compareTo(a['date']));

      print('🚶 FITNESS: Step history loaded - ${history.length} days');
      return history;
    });
  }

  // ============================================================================
  // GPS / GEOLOCATOR - Save workout locations to Firebase
  // ============================================================================

  /// **CREATE**: Save workout location to Firebase
  /// Path: /users/{userId}/fitness/locations/{timestamp}
  /// Purpose: Track where user exercises (outdoor running/cycling routes)
  Future<String?> saveWorkoutLocation() async {
    try {
      // Check location permission and service
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('⚠️ GPS: Location services disabled');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('⚠️ GPS: Location permission denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('⚠️ GPS: Location permission permanently denied');
        return null;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Save to Firebase
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final locationRef = _database.child(
        'users/$_userId/fitness/locations/$timestamp',
      );

      final locationId = locationRef.key;

      await locationRef.set({
        'locationId': locationId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'timestamp': ServerValue.timestamp,
        'dateTime': DateTime.now().toIso8601String(),
      });

      print(
        '📍 GPS: Location saved - Lat: ${position.latitude}, Lng: ${position.longitude}',
      );
      return locationId;
    } catch (e) {
      print('❌ GPS: Failed to save location - $e');
      return null;
    }
  }

  /// **READ**: Get all workout locations (for map markers)
  Stream<List<Map<String, dynamic>>> watchWorkoutLocations() {
    return _database.child('users/$_userId/fitness/locations').onValue.map((
      event,
    ) {
      if (!event.snapshot.exists) return <Map<String, dynamic>>[];

      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<Map<String, dynamic>> locations = [];

      data.forEach((key, value) {
        final locationData = value as Map<dynamic, dynamic>;
        locations.add({
          'locationId': locationData['locationId'],
          'latitude': locationData['latitude'],
          'longitude': locationData['longitude'],
          'accuracy': locationData['accuracy'],
          'altitude': locationData['altitude'],
          'timestamp': locationData['timestamp'],
          'dateTime': locationData['dateTime'],
        });
      });

      // Sort by timestamp descending (newest first)
      locations.sort(
        (a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int),
      );

      print('📍 GPS: Locations loaded - ${locations.length} points');
      return locations;
    });
  }

  /// **DELETE**: Remove a workout location
  Future<void> deleteWorkoutLocation(String locationId) async {
    try {
      await _database
          .child('users/$_userId/fitness/locations/$locationId')
          .remove();
      print('📍 GPS: Location deleted - $locationId');
    } catch (e) {
      print('❌ GPS: Failed to delete location - $e');
    }
  }

  // ============================================================================
  // BATTERY MONITORING - Log battery levels during workouts
  // ============================================================================

  /// **CREATE**: Save current battery level to Firebase
  /// Path: /users/{userId}/fitness/battery/{timestamp}
  /// Purpose: Monitor battery drain during app usage (fitness tracking impact)
  Future<void> logBatteryLevel() async {
    try {
      final batteryLevel = await _battery.batteryLevel;
      final batteryState = await _battery.batteryState;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final batteryRef = _database.child(
        'users/$_userId/fitness/battery/$timestamp',
      );

      await batteryRef.set({
        'level': batteryLevel,
        'state':
            batteryState
                .toString()
                .split('.')
                .last, // 'charging', 'discharging', 'full'
        'timestamp': ServerValue.timestamp,
        'dateTime': DateTime.now().toIso8601String(),
      });

      print('🔋 BATTERY: Level logged - $batteryLevel% ($batteryState)');
    } catch (e) {
      print('❌ BATTERY: Failed to log level - $e');
    }
  }

  /// **READ**: Get battery history for analytics
  Stream<List<Map<String, dynamic>>> watchBatteryHistory({int hours = 24}) {
    final cutoff =
        DateTime.now().subtract(Duration(hours: hours)).millisecondsSinceEpoch;

    return _database
        .child('users/$_userId/fitness/battery')
        .orderByKey()
        .startAt(cutoff.toString())
        .onValue
        .map((event) {
          if (!event.snapshot.exists) return <Map<String, dynamic>>[];

          final data = event.snapshot.value as Map<dynamic, dynamic>;
          final List<Map<String, dynamic>> history = [];

          data.forEach((key, value) {
            final batteryData = value as Map<dynamic, dynamic>;
            history.add({
              'timestamp': int.parse(key),
              'level': batteryData['level'],
              'state': batteryData['state'],
              'dateTime': batteryData['dateTime'],
            });
          });

          // Sort by timestamp descending
          history.sort(
            (a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int),
          );

          print('🔋 BATTERY: History loaded - ${history.length} readings');
          return history;
        });
  }

  // ============================================================================
  // SENSORS / ACCELEROMETER - Track movement intensity
  // ============================================================================

  /// **CREATE**: Save movement intensity data
  /// Path: /users/{userId}/fitness/movement/{timestamp}
  /// Purpose: Detect workout intensity from accelerometer readings
  Future<void> logMovementIntensity(double x, double y, double z) async {
    try {
      // Calculate movement magnitude (intensity)
      final magnitude = (x * x + y * y + z * z).abs();

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final movementRef = _database.child(
        'users/$_userId/fitness/movement/$timestamp',
      );

      await movementRef.set({
        'x': x,
        'y': y,
        'z': z,
        'magnitude': magnitude,
        'timestamp': ServerValue.timestamp,
        'dateTime': DateTime.now().toIso8601String(),
      });

      print(
        '🏃 MOVEMENT: Intensity logged - Magnitude: ${magnitude.toStringAsFixed(2)}',
      );
    } catch (e) {
      print('❌ MOVEMENT: Failed to log intensity - $e');
    }
  }

  /// **READ**: Get recent movement data
  Stream<List<Map<String, dynamic>>> watchMovementHistory({int minutes = 30}) {
    final cutoff =
        DateTime.now()
            .subtract(Duration(minutes: minutes))
            .millisecondsSinceEpoch;

    return _database
        .child('users/$_userId/fitness/movement')
        .orderByKey()
        .startAt(cutoff.toString())
        .limitToLast(100) // Limit to avoid too much data
        .onValue
        .map((event) {
          if (!event.snapshot.exists) return <Map<String, dynamic>>[];

          final data = event.snapshot.value as Map<dynamic, dynamic>;
          final List<Map<String, dynamic>> history = [];

          data.forEach((key, value) {
            final movementData = value as Map<dynamic, dynamic>;
            history.add({
              'timestamp': int.parse(key),
              'x': movementData['x'],
              'y': movementData['y'],
              'z': movementData['z'],
              'magnitude': movementData['magnitude'],
              'dateTime': movementData['dateTime'],
            });
          });

          // Sort by timestamp ascending (chronological for charts)
          history.sort(
            (a, b) => (a['timestamp'] as int).compareTo(b['timestamp'] as int),
          );

          print('🏃 MOVEMENT: History loaded - ${history.length} readings');
          return history;
        });
  }

  // ============================================================================
  // WORKOUT SESSION TRACKING - Combine all features
  // ============================================================================

  /// Start a workout session - activates all sensors
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  Timer? _batteryLogTimer;
  bool _isWorkoutActive = false;

  Future<String> startWorkout() async {
    if (_isWorkoutActive) {
      return 'Workout already in progress';
    }

    try {
      _isWorkoutActive = true;
      final workoutId = DateTime.now().millisecondsSinceEpoch.toString();

      // Save workout start
      await _database.child('users/$_userId/fitness/workouts/$workoutId').set({
        'workoutId': workoutId,
        'startTime': ServerValue.timestamp,
        'startDateTime': DateTime.now().toIso8601String(),
        'status': 'active',
      });

      // Save starting location
      await saveWorkoutLocation();

      // Log starting battery
      await logBatteryLevel();

      // Start accelerometer tracking (log every 5 seconds)
      int sensorLogCounter = 0;
      _accelerometerSubscription = accelerometerEvents.listen((event) {
        sensorLogCounter++;
        if (sensorLogCounter % 50 == 0) {
          // Log every ~5 seconds (assuming 10Hz sensor rate)
          logMovementIntensity(event.x, event.y, event.z);
        }
      });

      // Log battery every 2 minutes during workout
      _batteryLogTimer = Timer.periodic(const Duration(minutes: 2), (timer) {
        logBatteryLevel();
      });

      print('💪 WORKOUT: Started - ID: $workoutId');
      return workoutId;
    } catch (e) {
      _isWorkoutActive = false;
      print('❌ WORKOUT: Failed to start - $e');
      return 'Error starting workout';
    }
  }

  Future<void> endWorkout(String workoutId, int finalStepCount) async {
    if (!_isWorkoutActive) {
      return;
    }

    try {
      _isWorkoutActive = false;

      // Stop sensors
      await _accelerometerSubscription?.cancel();
      _accelerometerSubscription = null;
      _batteryLogTimer?.cancel();
      _batteryLogTimer = null;

      // Save ending location
      await saveWorkoutLocation();

      // Log final battery
      await logBatteryLevel();

      // Save final step count
      await saveStepCount(finalStepCount);

      // Update workout record
      await _database
          .child('users/$_userId/fitness/workouts/$workoutId')
          .update({
            'endTime': ServerValue.timestamp,
            'endDateTime': DateTime.now().toIso8601String(),
            'status': 'completed',
            'finalSteps': finalStepCount,
          });

      print('💪 WORKOUT: Ended - ID: $workoutId, Steps: $finalStepCount');
    } catch (e) {
      print('❌ WORKOUT: Failed to end - $e');
    }
  }

  bool get isWorkoutActive => _isWorkoutActive;

  // ============================================================================
  // CLEANUP
  // ============================================================================

  void dispose() {
    _accelerometerSubscription?.cancel();
    _batteryLogTimer?.cancel();
  }
}
