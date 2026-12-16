import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';

class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  late final Stream<AccelerometerEvent> _accelerometer;
  late final Stream<GyroscopeEvent> _gyroscope;
  List<double> _offsets = [0, 0, 0];
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    _accelerometer = accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 40),
    );
    _gyroscope = gyroscopeEventStream();
    _loadOffsets();
  }

  Future<void> _loadOffsets() async {
    try {
      final offsets = await CalibrationStore.load();
      if (mounted) _offsets = offsets;
    } catch (e) {
      debugPrint('Calibration: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _calibrate() async {
    setState(() => _busy = true);
    final samples = StreamIterator(_accelerometer);
    final timer = Timer(const Duration(seconds: 5), samples.cancel);
    try {
      double x = 0, y = 0, z = 0;
      for (int i = 0; i < 50; i++) {
        if (!await samples.moveNext()) throw TimeoutException('No samples');
        if (!mounted) return;
        final event = samples.current;
        x += event.x;
        y += event.y;
        z += event.z;
      }
      final offsets = [x / 50, y / 50, z / 50 - 9.81];
      await CalibrationStore.save(offsets);
      if (mounted) setState(() => _offsets = offsets);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is TimeoutException
                ? 'Not enough readings in 5 seconds. Try again.'
                : 'Could not calibrate sensors. Try again.',
          ),
        ),
      );
    } finally {
      timer.cancel();
      await samples.cancel();
      if (mounted) setState(() => _busy = false);
    }
  }

  String _axes(double x, double y, double z) =>
      'X: ${x.toStringAsFixed(2)}   Y: ${y.toStringAsFixed(2)}   Z: ${z.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Lab')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Accelerometer (m/s²)', style: title),
                StreamBuilder<AccelerometerEvent>(
                  stream: _accelerometer,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Accelerometer unavailable');
                    }
                    final a = snapshot.data;
                    if (a == null) {
                      return const Text('Waiting for accelerometer data...');
                    }
                    return Text(
                      _axes(
                        a.x - _offsets[0],
                        a.y - _offsets[1],
                        a.z - _offsets[2],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Text('Current offsets'),
                Text(_axes(_offsets[0], _offsets[1], _offsets[2])),
                const SizedBox(height: 24),
                Text('Gyroscope (rad/s)', style: title),
                StreamBuilder<GyroscopeEvent>(
                  stream: _gyroscope,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Gyroscope unavailable');
                    }
                    final g = snapshot.data;
                    if (g == null) {
                      return const Text('Waiting for gyroscope data...');
                    }
                    return Text(_axes(g.x, g.y, g.z));
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Place your phone flat, screen up, and keep it still during calibration.',
                ),
                ElevatedButton(
                  onPressed: _busy ? null : _calibrate,
                  child: const Text('Calibrate Sensors'),
                ),
                if (_busy) const LinearProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
