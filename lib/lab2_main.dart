import 'package:flutter/material.dart';

// Sheet 2 checkpoint: fixed sample data before Sheet 3 replaces it with Dio.
// Run: flutter run -t lib/lab2_main.dart
void main() => runApp(const Lab2App());

class Lab2App extends StatefulWidget {
  const Lab2App({super.key});
  @override
  State<Lab2App> createState() => _Lab2AppState();
}

class _Lab2AppState extends State<Lab2App> {
  ThemeMode _themeMode = ThemeMode.light;
  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
      home: Lab2StartScreen(onToggleTheme: _toggleTheme),
    );
  }
}

class Lab2StartScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  const Lab2StartScreen({super.key, required this.onToggleTheme});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black
          : const Color(0xFF0F5A50),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: Icon(Icons.travel_explore, size: 50),
              ),
              const SizedBox(height: 20),
              const Text(
                'Wanderly',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Your next adventure starts here',
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Lab2DestinationsScreen(),
                  ),
                ),
                child: const Text('Start Exploring'),
              ),
              TextButton(
                onPressed: onToggleTheme,
                child: const Text(
                  'Toggle theme',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Lab2DestinationsScreen extends StatelessWidget {
  const Lab2DestinationsScreen({super.key});
  static const List<Map<String, String>> destinations = [
    {'name': 'Tokyo, Japan', 'category': 'City break'},
    {'name': 'Cairo, Egypt', 'category': 'History'},
    {'name': 'Bali, Indonesia', 'category': 'Beach'},
    {'name': 'Paris, France', 'category': 'Culture'},
    {'name': 'Interlaken, Switzerland', 'category': 'Nature'},
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Destinations')),
      body: SafeArea(
        child: ListView.builder(
          itemCount: destinations.length,
          itemBuilder: (context, index) => Card(
            child: ListTile(
              title: Text(destinations[index]['name']!),
              subtitle: Text(destinations[index]['category']!),
            ),
          ),
        ),
      ),
    );
  }
}
