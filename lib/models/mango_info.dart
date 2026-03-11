class MangoInfo {
  final String name;
  final String origin;
  final String taste;
  final String season;
  final String description;
  final String? imageUrl;

  MangoInfo({
    required this.name,
    required this.origin,
    required this.taste,
    required this.season,
    required this.description,
    this.imageUrl,
  });

  factory MangoInfo.fromJson(Map<String, dynamic> json) => MangoInfo(
    name: json['name'],
    origin: json['origin'],
    taste: json['taste'],
    season: json['season'],
    description: json['description'],
    imageUrl: json['imageUrl'],
  );

  factory MangoInfo.unknown(String name) => MangoInfo(
    name: name,
    origin: 'Unknown',
    taste: 'Unknown',
    season: 'Unknown',
    description: 'This mango is not in our database.',
    imageUrl: null,
  );
}
