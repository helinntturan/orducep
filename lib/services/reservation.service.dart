import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ReservationService {
  Future<List<dynamic>> getSlots(String facilityId, DateTime date) async {
    // Check if it's one of our new "static" facilities added in DataService
    if (facilityId.length <= 3 || facilityId.startsWith('10') || facilityId.startsWith('30')) {
      return _generateMockSlots(facilityId, date);
    }

    try {
      final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final response = await http.get(Uri.parse('${Constants.apiUrl}/Reservations/slots/$facilityId/$dateStr'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  List<dynamic> _generateMockSlots(String facilityId, DateTime date) {
    List<dynamic> slots = [];
    int startHour = 8;
    int endHour = 18;
    int intervalMinutes = 15;

    // Adjust based on facility types we know
    if (facilityId == '101') { // Lokanta
       startHour = 9; endHour = 20; intervalMinutes = 30;
    } else if (facilityId == '105') { // Serap Kuaför
       startHour = 8; endHour = 19; intervalMinutes = 30;
    }

    for (int h = startHour; h < endHour; h++) {
       for (int m = 0; m < 60; m += intervalMinutes) {
          final slotDate = DateTime(date.year, date.month, date.day, h, m);
          slots.add({
            'id': '${facilityId}_$h$m',
            'facilityId': facilityId,
            'startTime': slotDate.toIso8601String(),
            'endTime': slotDate.add(Duration(minutes: intervalMinutes)).toIso8601String(),
            'isAvailable': (h != 9 && h != 13), // Just a few "dolu" slots for visual variety
            'occupiedByUserId': null,
          });
       }
    }
    return slots;
  }

  Future<bool> lockSlot(String facilityId, String startTime, String endTime, String userId) async {
    // Mock success for static facilities
    if (facilityId.length <= 3 || facilityId.startsWith('10') || facilityId.startsWith('30')) {
      return true;
    }

    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Reservations/lock'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'facilityId': facilityId,
          'startTime': startTime,
          'endTime': endTime,
          'userId': userId,
        }),
      );
      // Usually success is 200 OK. We'll accept 2xx.
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }

  Future<bool> confirmReservation(String facilityId, String startTime, String userId) async {
    // Mock success for static facilities
    if (facilityId.length <= 3 || facilityId.startsWith('10') || facilityId.startsWith('30')) {
      return true;
    }

    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Reservations/confirm'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'facilityId': facilityId,
          'startTime': startTime,
          'userId': userId,
        }),
      );
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }

  Future<List<dynamic>> getMyReservations(String userId) async {
    try {
      final response = await http.get(Uri.parse('${Constants.apiUrl}/Reservations/my/$userId'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> cancelReservation(String reservationId) async {
    try {
      final response = await http.post(Uri.parse('${Constants.apiUrl}/Reservations/$reservationId/cancel'));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }

  String formatTime(String iso) {
    try {
      final date = DateTime.parse(iso).toLocal();
      return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return iso;
    }
  }
}
