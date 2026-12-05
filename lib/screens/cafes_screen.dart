import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../cafe.dart';

/// Lab 6 Task 4: Cafes Near You. Nearest first, Check In only within 100 m.
class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  Position? position;
  String? error;
  bool approximate = false;
  bool canOpenSettings = false;
  bool _locationOff = false;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  /// The lecture's function: all four checks, only the last line changed.
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, '
        'we cannot request permissions.',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Future<void> _locate() async {
    try {
      final p = await _determinePosition();
      final acc = await Geolocator.getLocationAccuracy();
      if (!mounted) return;
      setState(() {
        position = p;
        approximate = acc == LocationAccuracyStatus.reduced;
      });
    } on TimeoutException {
      // Must come before the general catch, or that one catches it first.
      if (!mounted) return;
      setState(() => error = 'No fix in 15 s. Try near a window.');
    } catch (e) {
      final text = '$e'; // the Future.error text
      if (!mounted) return;
      setState(() {
        error = text;
        _locationOff = text.contains('disabled');
        // Settings can only fix "location off" and "denied forever".
        canOpenSettings = _locationOff || text.contains('permanently');
      });
    }
  }

  void _tryAgain() {
    setState(() {
      position = null;
      error = null;
      canOpenSettings = false;
      _locationOff = false;
    });
    _locate();
  }

  Future<void> _openSettings() async {
    if (_locationOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  double _distanceTo(Cafe c) => Geolocator.distanceBetween(
        position!.latitude,
        position!.longitude,
        c.lat,
        c.lng,
      ); // metres

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (position == null && error == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_off, size: 40),
              const SizedBox(height: 12),
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _tryAgain,
                child: const Text('Try again'),
              ),
              if (canOpenSettings)
                TextButton(
                  onPressed: _openSettings,
                  child: const Text('Open settings'),
                ),
            ],
          ),
        ),
      );
    } else {
      final sorted = [...cafes]
        ..sort((a, b) => _distanceTo(a).compareTo(_distanceTo(b)));
      body = ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(
            'Accuracy: ± ${position!.accuracy.round()} m',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (approximate)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Approximate location: turn on Precise location to check in.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.orange),
              ),
            ),
          const SizedBox(height: 8),
          for (final c in sorted) _cafeTile(c),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cafes Near You')),
      body: SafeArea(child: body),
    );
  }

  Widget _cafeTile(Cafe c) {
    final m = _distanceTo(c);
    final km = (m / 1000).toStringAsFixed(2);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.local_cafe),
        title: Text(c.name),
        subtitle: Text('$km km away'),
        trailing: ElevatedButton(
          // Only with a precise fix, and only within 100 m.
          onPressed: !approximate && m <= 100
              ? () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Checked in at ${c.name}')),
                  )
              : null, // disabled
          child: const Text('Check In'),
        ),
      ),
    );
  }
}
