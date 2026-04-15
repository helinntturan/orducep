class Facility {
  final String id;
  final String name;
  final String type;
  final String? description;
  final bool isAppointmentBased;
  final String? openingTime;
  final String? closingTime;
  final int? bufferMinutes;
  final List<FacilityService>? services;

  Facility({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    required this.isAppointmentBased,
    this.openingTime,
    this.closingTime,
    this.bufferMinutes,
    this.services,
  });

  factory Facility.fromJson(Map<String, dynamic> json) {
    return Facility(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'other',
      description: json['description'],
      isAppointmentBased: json['isAppointmentBased'] ?? true,
      openingTime: json['openingTime'],
      closingTime: json['closingTime'],
      bufferMinutes: json['bufferMinutes'],
      services: (json['services'] as List?)
          ?.map((e) => FacilityService.fromJson(e))
          .toList(),
    );
  }
}

class FacilityService {
  final String name;
  final double price;

  FacilityService({required this.name, required this.price});

  factory FacilityService.fromJson(Map<String, dynamic> json) {
    return FacilityService(
      name: json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
