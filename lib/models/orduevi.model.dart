class Orduevi {
  final String id;
  final String name;
  final String location;
  final String? contactNumber;
  final String? description;
  final String? imageUrl;

  Orduevi({
    required this.id,
    required this.name,
    required this.location,
    this.contactNumber,
    this.description,
    this.imageUrl,
  });

  factory Orduevi.fromJson(Map<String, dynamic> json) {
    return Orduevi(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      contactNumber: json['contactNumber'],
      description: json['description'],
      imageUrl: json['imageUrl'] ?? 'assets/orduevi.png',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'contactNumber': contactNumber,
    'description': description,
    'imageUrl': imageUrl,
  };
}
