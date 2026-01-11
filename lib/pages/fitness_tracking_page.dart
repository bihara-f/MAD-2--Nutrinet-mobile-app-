import 'package:flutter/material.dart';
import 'dart:async';
import '../services/firebase_fitness_service.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Fitness Tracking Page - Workout tracking with device capabilities
///
/// Device Capabilities Used:
/// 1. ACCELEROMETER (sensors_plus) - Tracks movement intensity during workouts
///    Purpose: Measure workout intensity and count steps based on movement
///
/// 2. GPS/GEOLOCATOR - Saves workout location coordinates
///    Purpose: Track where users work out for location-based nutrition recommendations
///
/// 3. CAMERA - Available in Profile page for profile pictures
///    Purpose: Users can take/upload photos to personalize their profile
///
/// Integration with Nutrition App:
/// - Movement data helps calculate calorie burn
/// - Step count determines activity level for meal plan recommendations
/// - Location data can suggest nearby healthy food options (future feature)
/// - All data synced with Firebase for personalized nutrition insights
class FitnessTrackingPage extends StatefulWidget {
  const FitnessTrackingPage({super.key});

  @override
  State<FitnessTrackingPage> createState() => _FitnessTrackingPageState();
}

class _FitnessTrackingPageState extends State<FitnessTrackingPage> {
  final FirebaseFitnessService _fitnessService = FirebaseFitnessService();

  // Simulated step counter (in real app, would use pedometer package)
  int _stepCount = 0;
  Timer? _stepTimer;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  bool _isTracking = false;
  String? _currentWorkoutId;

  // Accelerometer visual feedback
  double _accelerometerX = 0;
  double _accelerometerY = 0;
  double _accelerometerZ = 0;
  double _movementIntensity = 0;

  @override
  void initState() {
    super.initState();
    _loadTodaySteps();
  }

  Future<void> _loadTodaySteps() async {
    final steps = await _fitnessService.getStepCount(DateTime.now());
    if (mounted) {
      setState(() {
        _stepCount = steps;
      });
    }
  }

  void _startTracking() {
    if (_isTracking) return;

    setState(() {
      _isTracking = true;
    });

    // Start workout session
    _fitnessService.startWorkout().then((workoutId) {
      _currentWorkoutId = workoutId;
    });

    // Track steps based on accelerometer movement intensity
    // Only increment when significant movement detected
    _stepTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted && _isTracking && _movementIntensity > 5) {
        setState(() {
          // Increment based on movement intensity
          int stepsToAdd = (_movementIntensity / 5).round();
          _stepCount += stepsToAdd.clamp(1, 3);
        });

        // Save to Firebase every 20 seconds
        if (timer.tick % 10 == 0) {
          _fitnessService.saveStepCount(_stepCount);
        }
      }
    });

    // Monitor accelerometer for movement
    double lastMagnitude = 0;
    _accelerometerSubscription = accelerometerEvents.listen((event) {
      final magnitude =
          (event.x * event.x + event.y * event.y + event.z * event.z).abs();

      // Update visual feedback
      if (mounted) {
        setState(() {
          _accelerometerX = event.x;
          _accelerometerY = event.y;
          _accelerometerZ = event.z;
          _movementIntensity = magnitude;
        });
      }

      // Log significant movement changes
      if ((magnitude - lastMagnitude).abs() > 5) {
        _fitnessService.logMovementIntensity(event.x, event.y, event.z);
        lastMagnitude = magnitude;
      }
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '🏃 Workout started! Tracking movement with accelerometer and GPS',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _stopTracking() {
    if (!_isTracking) return;

    setState(() {
      _isTracking = false;
    });

    // Stop timers and subscriptions
    _stepTimer?.cancel();
    _accelerometerSubscription?.cancel();

    // End workout session
    if (_currentWorkoutId != null) {
      _fitnessService.endWorkout(_currentWorkoutId!, _stepCount);
    }

    // Save final step count
    _fitnessService.saveStepCount(_stepCount);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Workout completed! $_stepCount steps recorded'),
          backgroundColor: Colors.blue,
        ),
      );
    }
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    _accelerometerSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Tracking'),
        backgroundColor: const Color(0xFF0993A3),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Tracking Status Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors:
                      _isTracking
                          ? [Colors.green[400]!, Colors.green[600]!]
                          : [Colors.grey[300]!, Colors.grey[400]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color:
                        _isTracking
                            ? Colors.green.withOpacity(0.3)
                            : Colors.grey.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    _isTracking
                        ? Icons.directions_run
                        : Icons.pause_circle_outline,
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isTracking ? 'TRACKING ACTIVE' : 'TRACKING PAUSED',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Step Counter Display
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'STEPS TODAY',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _stepCount.toString(),
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Start/Stop Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isTracking ? _stopTracking : _startTracking,
                      icon: Icon(
                        _isTracking ? Icons.stop : Icons.play_arrow,
                        size: 28,
                      ),
                      label: Text(
                        _isTracking ? 'STOP WORKOUT' : 'START WORKOUT',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor:
                            _isTracking ? Colors.red : Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Info Card explaining capabilities
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Text(
                        'Device Capabilities in Use',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[900],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildCapabilityRow(
                    Icons.sensors,
                    'Accelerometer',
                    'Detects movement intensity',
                  ),
                  const SizedBox(height: 8),
                  _buildCapabilityRow(
                    Icons.location_on,
                    'GPS',
                    'Tracks workout location',
                  ),
                  const SizedBox(height: 8),
                  _buildCapabilityRow(
                    Icons.wifi,
                    'Network',
                    'Syncs data to Firebase',
                  ),
                ],
              ),
            ),

            // Accelerometer Sensor Display - Visual Feedback
            if (_isTracking)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildHistoryCard(
                  title: 'Movement Sensors (Accelerometer)',
                  icon: Icons.sensors,
                  color: Colors.purple,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Movement intensity indicator
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Movement Intensity:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getIntensityColor(),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _getIntensityLevel(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // X, Y, Z axis display
                        _buildAxisDisplay(
                          'X-Axis',
                          _accelerometerX,
                          Colors.red,
                        ),
                        const SizedBox(height: 12),
                        _buildAxisDisplay(
                          'Y-Axis',
                          _accelerometerY,
                          Colors.green,
                        ),
                        const SizedBox(height: 12),
                        _buildAxisDisplay(
                          'Z-Axis',
                          _accelerometerZ,
                          Colors.blue,
                        ),
                        const SizedBox(height: 16),
                        // Info text
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.purple[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.purple[700],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Real-time data from device accelerometer sensor',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.purple[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Step History Card
            _buildHistoryCard(
              title: 'Step History',
              icon: Icons.timeline,
              color: Colors.blue,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _fitnessService.watchStepHistory(days: 7),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No step data yet. Start tracking!'),
                      ),
                    );
                  }

                  final history = snapshot.data!;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: history.length > 3 ? 3 : history.length,
                    itemBuilder: (context, index) {
                      final data = history[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.directions_walk,
                          color: Colors.blue,
                        ),
                        title: Text('${data['steps']} steps'),
                        subtitle: Text(data['date']),
                        trailing: const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // GPS Locations Card
            _buildHistoryCard(
              title: 'Workout Locations',
              icon: Icons.location_on,
              color: Colors.red,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _fitnessService.watchWorkoutLocations(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('No locations recorded yet'),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final locationId =
                                  await _fitnessService.saveWorkoutLocation();
                              if (locationId != null && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('📍 Location saved!'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.add_location),
                            label: const Text('Save Current Location'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final locations = snapshot.data!;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: locations.length > 3 ? 3 : locations.length,
                    itemBuilder: (context, index) {
                      final loc = locations[index];
                      return ListTile(
                        leading: const Icon(Icons.place, color: Colors.red),
                        title: Text(
                          'Lat: ${loc['latitude'].toStringAsFixed(4)}, '
                          'Lng: ${loc['longitude'].toStringAsFixed(4)}',
                        ),
                        subtitle: Text(
                          'Accuracy: ${loc['accuracy'].toStringAsFixed(1)}m',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.grey),
                          onPressed:
                              () => _fitnessService.deleteWorkoutLocation(
                                loc['locationId'],
                              ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Movement Intensity Card
            _buildHistoryCard(
              title: 'Movement Intensity',
              icon: Icons.show_chart,
              color: Colors.purple,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _fitnessService.watchMovementHistory(minutes: 30),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No movement data. Start workout to track!',
                        ),
                      ),
                    );
                  }

                  final movements = snapshot.data!;
                  final avgIntensity =
                      movements.fold<double>(
                        0,
                        (sum, m) => sum + m['magnitude'],
                      ) /
                      movements.length;

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              'Average Movement Intensity',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              avgIntensity.toStringAsFixed(2),
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${movements.length} readings in last 30 min',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: movements.length > 3 ? 3 : movements.length,
                        itemBuilder: (context, index) {
                          final data = movements[index];
                          return ListTile(
                            leading: const Icon(
                              Icons.waves,
                              color: Colors.purple,
                            ),
                            title: Text(
                              'Intensity: ${data['magnitude'].toStringAsFixed(2)}',
                            ),
                            subtitle: Text(
                              'X:${data['x'].toStringAsFixed(1)} '
                              'Y:${data['y'].toStringAsFixed(1)} '
                              'Z:${data['z'].toStringAsFixed(1)}',
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }

  // Helper methods for accelerometer visual feedback
  Color _getIntensityColor() {
    if (_movementIntensity < 10) return Colors.green;
    if (_movementIntensity < 20) return Colors.orange;
    return Colors.red;
  }

  String _getIntensityLevel() {
    if (_movementIntensity < 10) return 'Light';
    if (_movementIntensity < 20) return 'Moderate';
    return 'Intense';
  }

  Widget _buildAxisDisplay(String label, double value, Color color) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (value.abs() / 20).clamp(0.0, 1.0),
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 60,
                    child: Text(
                      value.toStringAsFixed(2),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCapabilityRow(IconData icon, String title, String description) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue[700]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                description,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
