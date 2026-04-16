class Character {
  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.gender,
    required this.type,
    required this.origin,
    required this.location,
    required this.image,
    required this.episodes,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    final episodes = json['episode'] as List<dynamic>? ?? const <dynamic>[];

    return Character(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      status: json['status'] as String? ?? '',
      species: json['species'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      type: json['type'] as String? ?? '',
      origin: _readNestedName(json['origin']),
      location: _readNestedName(json['location']),
      image: json['image'] as String? ?? '',
      episodes: episodes.length,
    );
  }

  final int id;
  final String name;
  final String status;
  final String species;
  final String gender;
  final String type;
  final String origin;
  final String location;
  final String image;
  final int episodes;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'gender': gender,
      'type': type,
      'origin': <String, dynamic>{'name': origin},
      'location': <String, dynamic>{'name': location},
      'image': image,
      'episode': List<String>.filled(episodes, ''),
    };
  }

  static String _readNestedName(dynamic rawValue) {
    if (rawValue is Map) {
      return rawValue['name'] as String? ?? '';
    }

    return '';
  }
}
