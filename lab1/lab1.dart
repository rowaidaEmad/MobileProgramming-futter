// Sheet 1 Part B. Run with: dart run lab1/lab1.dart
// ignore_for_file: constant_identifier_names, non_constant_identifier_names, avoid_print, equal_elements_in_set

enum Environment { development, staging, production }

bool isEven(int n) => n % 2 == 0;

String greetUser({required String name, String title = 'User'}) =>
    'Hello, $title $name!';

void grading(int score) {
  if (score >= 50) {
    print('Passed');
  } else {
    print('Failed');
  }
}

void main() {
  String name = 'Wanderly';
  int year = 2026;
  double version = 1.0;
  bool isStable = true;
  Runes architecturalRune = Runes('\u{1F3D7}');
  String badgeString = String.fromCharCodes(architecturalRune);
  const double MAX_RATIO = 0.85;
  String SYSTEM_CODE =
      '''
Travel application
Dart foundations
Environment: ${Environment.production.name}
''';
  Set<int> weights = {10, 20, 20, 30, 30};
  Map<String, dynamic> pipelineConfig = {
    'env': Environment.production,
    'ratio': MAX_RATIO,
    'badge': badgeString,
    'node_weights': weights.toList(),
  };
  print('Name: $name');
  print('Year: $year');
  print('Version: $version');
  print('Stable: $isStable');
  print('Environments: ${Environment.values}');
  print('Runes: $architecturalRune');
  print('Badge: $badgeString');
  print('Maximum ratio: $MAX_RATIO');
  print('System code: $SYSTEM_CODE');
  print('Unique weights: $weights');
  print('Pipeline: $pipelineConfig');
  // Sheet 1 mixes nodeWeights/node_weights; use its required four-key map.
  for (final weight in pipelineConfig['node_weights'] as List<int>) {
    print(weight);
  }
  print('4 is even: ${isEven(4)}');
  print('7 is even: ${isEven(7)}');
  print(greetUser(name: 'Rowaida'));
  print(greetUser(name: 'Rowaida', title: 'Engineer'));
  grading(50);
  grading(49);
}
