class FacilityResource {
  final String id;
  final String name;
  final String type; // Chair, Table, Room, Staff, Generic
  final int capacity;
  final String? tags;

  FacilityResource({
    required this.id,
    required this.name,
    required this.type,
    this.capacity = 1,
    this.tags,
  });

  factory FacilityResource.fromJson(Map<String, dynamic> json) {
    return FacilityResource(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'Generic',
      capacity: json['capacity'] ?? 1,
      tags: json['tags'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'capacity': capacity,
      'tags': tags,
    };
  }
}
