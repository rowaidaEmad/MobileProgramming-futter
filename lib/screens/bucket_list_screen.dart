import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../widgets/flag_image.dart';
import '../services/wikipedia_launcher.dart';

// Lab 4 · Task 3
// Shows only the destinations the user saved with the heart.
class BucketListScreen extends StatelessWidget {
  final List<Destination> savedDestinations;

  const BucketListScreen({super.key, required this.savedDestinations});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bucket List')),
      body: SafeArea(
        child: savedDestinations.isEmpty
            ? const Center(
                child: Text('Tap a heart in the Directory to save a place'),
              )
            : ListView.builder(
                itemCount: savedDestinations.length,
                itemBuilder: (context, index) {
                  final d = savedDestinations[index];
                  return Card(
                    child: ListTile(
                      leading: FlagImage(url: d.flagUrl),
                      title: Text(d.name),
                      subtitle: Text(
                        '${d.capital} • ${d.region} • Population: ${d.population}',
                      ),
                      onTap: () => WikipediaLauncher.open(d.name),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
