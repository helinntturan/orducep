class Facility {
  final String id;
  final String name;
  final String type;        // category'den türetilir
  final String category;   // TimeBased, CapacityBased, SpaceBased
  final String appointmentMode; // AppointmentOnly, Mixed, WalkInOnly
  final String? description;
  final String? icon;
  final bool isAppointmentBased;
  final String? openingTime;
  final String? closingTime;
  final int? bufferMinutes;
  final int? defaultSlotDurationMinutes;
  final int? maxConcurrency;
  final List<FacilityService>? services;
  final Map<String, List<String>>? weeklyMenu;

  Facility({
    required this.id,
    required this.name,
    required this.type,
    this.category = 'TimeBased',
    this.appointmentMode = 'AppointmentOnly',
    this.description,
    this.icon,
    required this.isAppointmentBased,
    this.openingTime,
    this.closingTime,
    this.bufferMinutes,
    this.defaultSlotDurationMinutes,
    this.maxConcurrency,
    this.services,
    this.weeklyMenu,
  });

  factory Facility.fromJson(Map<String, dynamic> json) {
    // category → type dönüşümü
    final String category = json['category'] ?? 'TimeBased';
    final String name = json['name'] ?? '';
    final String nameLower = name.toLowerCase();

    String type = 'appointment';
    if (nameLower.contains('berber') || nameLower.contains('kuaför') || nameLower.contains('kuafor')) {
      type = 'barber';
    } else if (nameLower.contains('lokanta') || nameLower.contains('restaurant') ||
               nameLower.contains('yemek') || nameLower.contains('cafe') ||
               nameLower.contains('çay') || nameLower.contains('meyhane')) {
      type = 'restaurant';
    } else if (nameLower.contains('pide') || nameLower.contains('lahmacun') ||
               nameLower.contains('pastane') || nameLower.contains('fırın')) {
      type = 'pastry';
    } else if (nameLower.contains('spor') || nameLower.contains('fitness') ||
               nameLower.contains('yüzme') || nameLower.contains('havuz')) {
      type = 'sports';
    } else if (category == 'TimeBased') {
      type = 'appointment';
    } else {
      type = 'walk-in';
    }

    final bool isAppointment = json['appointmentMode'] != 'WalkInOnly';

    return Facility(
      id: json['id']?.toString() ?? '',
      name: name,
      type: type,
      category: category,
      appointmentMode: json['appointmentMode'] ?? 'AppointmentOnly',
      description: json['description'],
      icon: json['icon'],
      isAppointmentBased: isAppointment,
      openingTime: json['openingTime'],
      closingTime: json['closingTime'],
      bufferMinutes: json['bufferMinutes'],
      defaultSlotDurationMinutes: json['defaultSlotDurationMinutes'],
      maxConcurrency: json['maxConcurrency'],
      services: (json['services'] as List?)
          ?.map((e) => FacilityService.fromJson(e))
          .toList(),
      weeklyMenu: (json['weeklyMenu'] ?? json['WeeklyMenu'] as Map?)?.map(
        (key, value) => MapEntry(key as String, (value as List).cast<String>()),
      ),
    );
  }
}

class FacilityService {
  final String? id;
  final String name;
  final double price;
  final String? category;
  final int? durationMinutes;

  FacilityService({
    this.id,
    required this.name,
    required this.price,
    this.category,
    this.durationMinutes,
  });

  factory FacilityService.fromJson(Map<String, dynamic> json) {
    return FacilityService(
      id: json['id']?.toString(),
      name: json['serviceName'] ?? json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'],
      durationMinutes: json['durationMinutes'] ?? json['estimatedDurationInMinutes'],
    );
  }
}
