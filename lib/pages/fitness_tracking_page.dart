import 'package:flutter/material.dart';
import 'dart:async';
import '../services/firebase_fitness_service.dart';
import 'package:sensors_plus/sensors_plus.dart';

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

    // Simulate step counting (increment every second)
    _stepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _isTracking) {
        setState(() {
          _stepCount += (5 + (timer.tick % 3)); // Simulate 5-7 steps per second
        });

        // Save to Firebase every 10 seconds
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

      // Log significant movement changes
      if ((magnitude - lastMagnitude).abs() > 5) {
        _fitnessService.logMovementIntensity(event.x, event.y, event.z);
        lastMagnitude = magnitude;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '🏃 Workout started! Tracking steps, GPS, battery, and movement',
        ),
        backgroundColor: Colors.green,
      ),
    );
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Workout completed! $_stepCount steps recorded'),
        backgroundColor: Colors.blue,
      ),
    );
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
                    itemCount: history.length > 7 ? 7 : history.length,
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
                    itemCount: locations.length > 5 ? 5 : locations.length,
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

            // Battery Monitoring Card
            _buildHistoryCard(
              title: 'Battery Monitoring',
              icon: Icons.battery_charging_full,
              color: Colors.orange,
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _fitnessService.watchBatteryHistory(hours: 24),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('No battery data yet'),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              _fitnessService.logBatteryLevel();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('🔋 Battery level logged!'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            },
                            icon: const Icon(Icons.battery_saver),
                            label: const Text('Log Battery Now'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final history = snapshot.data!;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: history.length > 5 ? 5 : history.length,
                    itemBuilder: (context, index) {
                      final data = history[index];
                      return ListTile(
                        leading: Icon(
                          Icons.battery_full,
                          color: data['level'] > 50 ? Colors.green : Colors.red,
                        ),
                        title: Text('${data['level']}% - ${data['state']}'),
                        subtitle: Text(
                          data['dateTime'].toString().split('.')[0],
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
}
