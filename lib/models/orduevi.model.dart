class Orduevi {
  final String id;
  final String name;
  final String location;
  final String? address; // Yeni eklenen alan
  final String? imageUrl;
  final String? description;
  final String? contactNumber;
  final double rating;
  final int reviewCount;
  final double lat;
  final double lng;
  double? distance;

  Orduevi({
    required this.id,
    required this.name,
    required this.location,
    this.address,
    this.imageUrl,
    this.description,
    this.contactNumber,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.lat,
    required this.lng,
    this.distance,
  });

  factory Orduevi.fromJson(Map<String, dynamic> json) {
    return Orduevi(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      address: json['address'], // JSON'dan al
      imageUrl: json['imageUrl'],
      description: json['description'],
      contactNumber: json['contactNumber'],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
       lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
