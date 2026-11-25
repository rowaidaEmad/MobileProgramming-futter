// Task 6
// One country from the API, turned from JSON into a Dart object.
//
// {
//   "name": "Egypt",
//   "capital": "Cairo",
//   "region": "Africa",
//   "population": 105914499,
//   "alpha2Code": "EG"
// }
class Destination {
  final String name;
  final String capital;
  final String region;
  final int population;
  final String flagUrl;

  const Destination({
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    // A few territories have no capital: show 'N/A' instead
    final capital = json['capital'] as String? ?? '';
    // The API sends no flag picture, only a two-letter code (e.g. "EG")
    final code = (json['alpha2Code'] as String? ?? '').toLowerCase();

    return Destination(
      name: json['name'] as String,
      capital: capital.isEmpty ? 'N/A' : capital,
      region: json['region'] as String? ?? '',
      population: json['population'] as int? ?? 0,
      flagUrl: 'https://flagcdn.com/w80/$code.png',
    );
  }

  // Lab 4 · Task 4
  // One row of the SQLite 'destinations' table
  Map<String, dynamic> toMap() => {
    'name': name,
    'capital': capital,
    'region': region,
    'population': population,
    'flagUrl': flagUrl,
  };

  factory Destination.fromMap(Map<String, dynamic> map) => Destination(
    name: map['name'] as String,
    capital: map['capital'] as String,
    region: map['region'] as String,
    population: map['population'] as int,
    flagUrl: map['flagUrl'] as String,
  );
}
