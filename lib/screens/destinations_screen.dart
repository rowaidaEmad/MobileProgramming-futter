import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';
import '../state/favorites_cubit.dart';
import 'cafes_screen.dart';

import 'package:flutter/material.dart';

import '../destinations_view_model.dart';
import '../widgets/flag_image.dart';
import '../services/wikipedia_launcher.dart';
import 'bucket_list_screen.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';

// Lab 3 · Task 7, Lab 4 · Task 5
class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  // Created once, with the State
  final DestinationsViewModel viewModel = DestinationsViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.load();
    _startListening();
  }

  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0, 0, 0];
  static const _threshold = 12.0;
  DateTime? _lastShake;
  bool _dialogOpen = false;

  Future<void> _loadOffsets() async {
    try {
      _offsets = await CalibrationStore.load();
    } catch (e) {
      debugPrint('Calibration: $e');
    }
  }

  Future<void> _startListening() async {
    await _loadOffsets();
    if (!mounted) return;
    _shakeSub = accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 40),
    ).listen(_onMotion, onError: (Object e) => debugPrint('Accelerometer: $e'));
  }

  void _onMotion(AccelerometerEvent event) {
    final x = event.x - _offsets[0];
    final y = event.y - _offsets[1];
    final z = event.z - _offsets[2];
    final force = sqrt(x * x + y * y + z * z);
    if ((force - 9.81).abs() <= _threshold) return;
    if (!mounted ||
        _dialogOpen ||
        ModalRoute.of(context)?.isCurrent != true ||
        viewModel.destinations.isEmpty) {
      return;
    }
    final now = DateTime.now();
    if (_lastShake != null &&
        now.difference(_lastShake!) < const Duration(seconds: 1)) {
      return;
    }
    _lastShake = now;
    _surprise();
  }

  Future<void> _surprise() async {
    final favorites = context.read<FavoritesCubit>();
    final destinations = viewModel.destinations;
    final d = destinations[Random().nextInt(destinations.length)];
    _dialogOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Surprise Me'),
          content: Row(
            children: [
              FlagImage(url: d.flagUrl),
              const SizedBox(width: 12),
              Expanded(child: Text(d.name)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Shake again'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!favorites.state.contains(d.name)) favorites.toggle(d.name);
                Navigator.pop(context);
              },
              child: const Text('Save to Bucket List'),
            ),
          ],
        ),
      );
    } finally {
      _dialogOpen = false;
    }
  }

  void _openBucketList() {
    final saved = context.read<FavoritesCubit>().state;
    final list = viewModel.destinations
        .where((d) => saved.contains(d.name))
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BucketListScreen(savedDestinations: list),
      ),
    );
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
        actions: [
          IconButton(
            tooltip: 'My Profile',
            icon: const Icon(Icons.person),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
              if (mounted) await _loadOffsets();
            },
          ),
          IconButton(
            tooltip: 'Cafes Near You',
            icon: const Icon(Icons.local_cafe),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CafesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Travel Buddies',
            icon: const Icon(Icons.groups),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BuddiesScreen()),
              );
            },
          ),
          // Lab 4 · Task 3: open the Bucket List
          IconButton(
            tooltip: 'My Bucket List',
            icon: const Icon(Icons.bookmark),
            onPressed: _openBucketList,
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, child) {
            final destinations = viewModel.destinations;

            // Lab 4 · Task 4: data first (live or cached), even if the fetch failed
            if (destinations.isNotEmpty) {
              return BlocBuilder<FavoritesCubit, Set<String>>(
                builder: (context, favoriteNames) => ListView.builder(
                  itemCount: destinations.length,
                  itemBuilder: (context, index) {
                    final d = destinations[index];
                    final isFavorite = favoriteNames.contains(d.name);
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        color: isFavorite
                            ? Colors.orange.withValues(alpha: 0.22)
                            : Colors.transparent,
                        child: ListTile(
                          leading: FlagImage(url: d.flagUrl), // Lab 3 · Task 8
                          title: Text(d.name),
                          subtitle: Text(
                            '${d.capital} • ${d.region} • Population: ${d.population}',
                          ),
                          // Lab 4 · Task 1: the heart
                          trailing: IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite
                                  ? Colors.redAccent
                                  : Colors.grey,
                            ),
                            onPressed: () =>
                                context.read<FavoritesCubit>().toggle(d.name),
                          ),
                          // Open the country's Wikipedia page when tapped
                          onTap: () => WikipediaLauncher.open(d.name),
                        ),
                      ),
                    );
                  },
                ),
              );
            }

            // Nothing to show yet: spinner while loading, otherwise the error
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(viewModel.errorMessage ?? 'No destinations found'),
                  ElevatedButton(
                    onPressed: viewModel.fetchDestinations,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
