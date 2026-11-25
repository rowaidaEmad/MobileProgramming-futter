import 'package:flutter/material.dart';

import '../destinations_view_model.dart';
import '../widgets/flag_image.dart';
import '../services/wikipedia_launcher.dart';
import 'bucket_list_screen.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';

// Lab 3 · Task 7, Lab 4 · Task 5
// The screen only draws what the ViewModel holds and forwards taps to it.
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
  }

  @override
  void dispose() {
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BucketListScreen(
                    savedDestinations: viewModel.savedDestinations,
                  ),
                ),
              );
            },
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
              return ListView.builder(
                itemCount: destinations.length,
                itemBuilder: (context, index) {
                  final d = destinations[index];
                  final isFavorite = viewModel.favoriteNames.contains(d.name);
                  return Card(
                    child: ListTile(
                      leading: FlagImage(url: d.flagUrl), // Lab 3 · Task 8
                      title: Text(d.name),
                      subtitle: Text(
                        '${d.capital} • ${d.region} • Population: ${d.population}',
                      ),
                      // Lab 4 · Task 1: the heart
                      trailing: IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.redAccent : Colors.grey,
                        ),
                        onPressed: () => viewModel.toggleFavorite(d.name),
                      ),
                      // Open the country's Wikipedia page when tapped
                      onTap: () => WikipediaLauncher.open(d.name),
                    ),
                  );
                },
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
