import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import 'dart:async';

/// Daily Steps Widget - Displays real-time step count
///
/// Device Capability: Pedometer/Step Counter
/// Purpose: Track daily physical activity for calorie burn calculation
/// Integration: Helps recommend appropriate nutrition packages based on activity level
///
class DailyStepsWidget extends StatefulWidget {
  const DailyStepsWidget({super.key});

  @override
  State<DailyStepsWidget> createState() => _DailyStepsWidgetState();
}

class _DailyStepsWidgetState extends State<DailyStepsWidget> {
  int _steps = 0;
  StreamSubscription<StepCount>? _stepCountStream;
  Timer? _simulationTimer;
  String _status = 'Initializing...';
  bool _isSimulated = false;

  @override
  void initState() {
    super.initState();
    _initPedometer();
  }

  void _initPedometer() {
    try {
      _stepCountStream = Pedometer.stepCountStream.listen(
        _onStepCount,
        onError: _onStepCountError,
        cancelOnError: false,
      );
      setState(() {
        _status = 'Active';
        _isSimulated = false;
      });
    } catch (e) {
      // Pedometer not available (emulator or no sensor) - use simulation
      _startSimulation();
    }
  }

  void _startSimulation() {
    setState(() {
      _status = 'Not Available (Emulator)';
      _isSimulated = true;
      _steps = 0; // Start at 0 - no fake updates
    });

    // No automatic simulation - steps stay at 0 unless real sensor available
    // This is more realistic behavior for an emulator
  }

  void _onStepCount(StepCount event) {
    if (mounted) {
      setState(() {
        _steps = event.steps;
        _status = 'Active';
        _isSimulated = false;
      });
    }
  }

  void _onStepCountError(error) {
    // Error with real sensor - switch to simulation
    _startSimulation();
  }

  String _getActivityLevel() {
    if (_steps < 3000) return 'Sedentary';
    if (_steps < 7000) return 'Lightly Active';
    if (_steps < 10000) return 'Active';
    return 'Very Active';
  }

  Color _getActivityColor() {
    if (_steps < 3000) return Colors.red;
    if (_steps < 7000) return Colors.orange;
    if (_steps < 10000) return Colors.blue;
    return Colors.green;
  }

  @override
  void dispose() {
    _stepCountStream?.cancel();
    _simulationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_getActivityColor().withOpacity(0.1), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.directions_walk,
                  color: _getActivityColor(),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Steps Today',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          _status,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (_isSimulated) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.videogame_asset,
                            size: 12,
                            color: Colors.grey[600],
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getActivityColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getActivityLevel(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _getActivityColor(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _steps.toString(),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: _getActivityColor(),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '/ 10,000 goal',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: (_steps / 10000).clamp(0.0, 1.0),
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(_getActivityColor()),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 12),
            // Calorie estimate
            Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Colors.orange,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  '${(_steps * 0.04).toStringAsFixed(0)} calories burned',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
