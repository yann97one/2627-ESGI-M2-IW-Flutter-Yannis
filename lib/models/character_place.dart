class CharacterPlace {
  final String name;
  final String url;

  const CharacterPlace({required this.name, required this.url});

  factory CharacterPlace.fromJson(Map<String, dynamic> json) {
    return CharacterPlace(
      name: json['name'] as String,
      url: json['url'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'url': url};

  /// Id du lieu extrait de l'URL (null si "unknown", dont l'url est vide).
  int? get id => url.isEmpty ? null : int.tryParse(url.split('/').last);
}
