import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';
import '../data/flat.dart';

/// Lab 6 Task 1 (live readings) + Task 2 bonus (calibration).
class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  List<double> offsets = [0, 0, 0];
  bool _calibrating = false;

  // Created once: setState rebuilds the screen, and a stream made inside
  // build() would be a new stream each time.
  late final Stream<AccelerometerEvent> _accel;
  late final Stream<GyroscopeEvent> _gyro;

  @override
  void initState() {
    super.initState();
    // Already a broadcast stream: the StreamBuilder and the calibration can
    // both listen, and the sensor stops once nobody is listening.
    _accel = accelerometerEventStream();
    _gyro = gyroscopeEventStream();
    _loadOffsets();
  }

  Future<void> _loadOffsets() async {
    final saved = await CalibrationStore.load();
    if (!mounted) return;
    setState(() => offsets = saved);
  }

  Future<void> _calibrate() async {
    setState(() => _calibrating = true); // button off
    try {
      final samples = await _accel
          .take(50)
          .timeout(const Duration(seconds: 5))
          .toList();
      final n = samples.length;
      double sx = 0, sy = 0, sz = 0;
      for (final s in samples) {
        sx += s.x;
        sy += s.y;
        sz += s.z;
      }
      // The formula below assumes gravity is all on Z. Calibrating an upright
      // or tilted phone would save wrong offsets, so refuse it.
      if (!isLyingFlat(sx / n, sy / n, sz / n)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lay the phone flat, screen up, then try again.'),
          ),
        );
        return;
      }
      // offset = what this phone reads - what it should read (0, 0, 9.81)
      final newOffsets = [sx / n - 0, sy / n - 0, sz / n - 9.81];
      await CalibrationStore.save(newOffsets);
      if (!mounted) return;
      setState(() => offsets = newOffsets);
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No sensor data...')));
    } finally {
      if (mounted) setState(() => _calibrating = false); // button on
    }
  }

  /// One card per sensor: a title, then the live reading.
  Widget _sensorCard(IconData icon, String title, List<Widget> children) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  /// X, Y and Z side by side, each with two decimals.
  Widget _axes(double x, double y, double z) {
    final colors = Theme.of(context).colorScheme;
    Widget box(String axis, double value) => Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(axis, style: TextStyle(color: colors.onPrimaryContainer)),
            const SizedBox(height: 4),
            Text(
              value.toStringAsFixed(2),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: colors.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
    return Row(children: [box('X', x), box('Y', y), box('Z', z)]);
  }

  @override
  Widget build(BuildContext context) {
    final smallStyle = Theme.of(context).textTheme.bodySmall;

    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Lab')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sensorCard(Icons.speed, 'Accelerometer (m/s²)', [
                  StreamBuilder<AccelerometerEvent>(
                    stream: _accel,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Text('Waiting for accelerometer data...');
                      }
                      final a = snapshot.data!;
                      return _axes(
                        a.x - offsets[0],
                        a.y - offsets[1],
                        a.z - offsets[2],
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Offsets: ${offsets[0].toStringAsFixed(2)}, '
                    '${offsets[1].toStringAsFixed(2)}, '
                    '${offsets[2].toStringAsFixed(2)}',
                    textAlign: TextAlign.center,
                    style: smallStyle,
                  ),
                ]),
                _sensorCard(Icons.screen_rotation, 'Gyroscope (rad/s)', [
                  StreamBuilder<GyroscopeEvent>(
                    stream: _gyro,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Text('Waiting for gyroscope data...');
                      }
                      final g = snapshot.data!;
                      return _axes(g.x, g.y, g.z);
                    },
                  ),
                ]),
                _sensorCard(Icons.tune, 'Calibration', [
                  const Text('Lay the phone flat with the screen up.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _calibrating ? null : _calibrate,
                    icon: const Icon(Icons.my_location),
                    label: Text(
                      _calibrating
                          ? 'Calibrating... hold still'
                          : 'Calibrate Sensors',
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
