class Reservation {
  final String id;
  final String facilityName;
  final String ordueviName;
  final DateTime startTime;
  final String status; // 'pending', 'confirmed', 'cancelled'

  Reservation({
    required this.id,
    required this.facilityName,
    required this.ordueviName,
    required this.startTime,
    required this.status,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id']?.toString() ?? '',
      facilityName: json['facilityName'] ?? '',
      ordueviName: json['ordueviName'] ?? '',
      startTime: DateTime.parse(json['startTime']),
      status: json['status'] ?? 'pending',
    );
  }
}
