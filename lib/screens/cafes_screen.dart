import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class Cafe {
  final String name;
  final double lat;
  final double lng;
  const Cafe(this.name, this.lat, this.lng);

  double distanceFrom(Position p) =>
      Geolocator.distanceBetween(p.latitude, p.longitude, lat, lng);
}

// Cairo coordinates from OpenStreetMap contributors via Mapcarta.
const cafes = [
  Cafe('El Fishawy', 30.04729, 31.26229),
  Cafe('Café Riche', 30.04697, 31.23824),
  Cafe('Groppi Garden - Tharwat', 30.05074, 31.24519),
];

class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  Position? _position;
  String? _error;
  bool _approximate = false;
  static const _off = 'Location services are disabled.';
  static const _blocked =
      'Location permissions are permanently denied. Enable them in settings.';

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<Position> _determinePosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error(_off);

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return Future.error(_blocked);
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Future<void> _loadLocation() async {
    setState(() {
      _position = null;
      _error = null;
    });
    try {
      final position = await _determinePosition();
      final accuracy = await Geolocator.getLocationAccuracy();
      if (!mounted) return;
      setState(() {
        _position = position;
        _approximate = accuracy != LocationAccuracyStatus.precise;
      });
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'Location timed out after 15 seconds.');
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is String ? e : 'Could not get your location.',
        );
      }
    }
  }

  Widget _buildBody() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            ElevatedButton(
              onPressed: _loadLocation,
              child: const Text('Try again'),
            ),
            if (_error == _off || _error == _blocked)
              TextButton(
                onPressed: _error == _off
                    ? Geolocator.openLocationSettings
                    : Geolocator.openAppSettings,
                child: const Text('Open settings'),
              ),
          ],
        ),
      );
    }
    final position = _position;
    if (position == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final sorted = List<Cafe>.from(cafes);
    sorted.sort(
      (a, b) => a.distanceFrom(position).compareTo(b.distanceFrom(position)),
    );
    return ListView(
      children: [
        Text(
          'Location accuracy: ±${position.accuracy.round()} m',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (_approximate)
          const Text('Approximate location. Check In needs Precise location.')
        else
          const Text('Check in within 100 metres of a cafe.'),
        const Divider(),
        for (final cafe in sorted) _cafeTile(cafe, cafe.distanceFrom(position)),
      ],
    );
  }

  Widget _cafeTile(Cafe cafe, double metres) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(cafe.name),
      subtitle: Text('${(metres / 1000).toStringAsFixed(2)} km'),
      trailing: ElevatedButton(
        onPressed: _approximate || metres > 100
            ? null
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Checked in at ${cafe.name}!')),
                );
              },
        child: const Text('Check In'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cafes Near You'),
        actions: [
          IconButton(
            tooltip: 'Refresh location',
            icon: const Icon(Icons.refresh),
            onPressed: _position == null ? null : _loadLocation,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.all(16), child: _buildBody()),
      ),
    );
  }
}
