import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ReservationService {
  static const String _mockStorageKey = 'mock_reservations';

  Future<List<dynamic>> getSlots(String facilityId, DateTime date) async {
    if (Constants.isMockMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      return await _generateMockSlots(facilityId, date);
    }

    try {
      final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Reservations/slots/$facilityId/$dateStr'),
        headers: Constants.headers,
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      // Fallback to mock on network failure for demo purposes
      return await _generateMockSlots(facilityId, date);
    }
  }

  Future<List<dynamic>> _generateMockSlots(String facilityId, DateTime date) async {
    List<dynamic> slots = [];
    int startHour = 8;
    int endHour = 18;
    int intervalMinutes = 15;

    if (facilityId == '101' || facilityId.contains('restaurant')) {
       startHour = 9; endHour = 20; intervalMinutes = 30;
    } else if (facilityId == '105' || facilityId.contains('barber')) {
       startHour = 8; endHour = 19; intervalMinutes = 30;
    }

    final prefs = await SharedPreferences.getInstance();
    final String? storedRes = prefs.getString(_mockStorageKey);
    List<dynamic> localReservations = storedRes != null ? jsonDecode(storedRes) : [];

    for (int h = startHour; h < endHour; h++) {
       for (int m = 0; m < 60; m += intervalMinutes) {
          final slotDate = DateTime(date.year, date.month, date.day, h, m);
          final slotId = '${facilityId}_$h$m';
          
          bool isOccupiedLocal = localReservations.any((res) => res['slotId'] == slotId && res['date'] == "${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}");

          slots.add({
            'id': slotId,
            'facilityId': facilityId,
            'startTime': slotDate.toIso8601String(),
            'endTime': slotDate.add(Duration(minutes: intervalMinutes)).toIso8601String(),
            'isAvailable': !isOccupiedLocal && (h != 9 && h != 13), // 9 & 13 mock as unavailable
            'occupiedByUserId': isOccupiedLocal ? 'current_user' : null,
          });
       }
    }
    return slots;
  }

  Future<bool> lockSlot(String facilityId, String startTime, String endTime, String userId) async {
    return true; // We skip locking in mock
  }

  Future<bool> confirmReservation(String facilityId, String facilityName, String ordueviName, String startTime, String userId, {String? slotId}) async {
    try {
      if (!Constants.isMockMode) {
        final response = await http.post(
          Uri.parse('${Constants.apiUrl}/Reservations/confirm'),
          headers: Constants.headers,
          body: jsonEncode({'facilityId': facilityId, 'startTime': startTime, 'userId': userId}),
        );
        if (response.statusCode >= 200 && response.statusCode < 300) return true;
      }
    } catch (_) {}

    // Fallback or Mock mode: Store locally
    final prefs = await SharedPreferences.getInstance();
    final String? storedRes = prefs.getString(_mockStorageKey);
    List<dynamic> localReservations = storedRes != null ? jsonDecode(storedRes) : [];
    
    final date = DateTime.parse(startTime).toLocal();
    final dateStr = "${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}";
    
    localReservations.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'slotId': slotId ?? '${facilityId}_${date.hour}${date.minute}',
      'facilityId': facilityId,
      'facilityName': facilityName,
      'ordueviName': ordueviName,
      'date': dateStr,
      'startTime': startTime,
      'userId': userId,
    });
    
    await prefs.setString(_mockStorageKey, jsonEncode(localReservations));
    return true;
  }

  Future<List<dynamic>> getMyReservations(String userId) async {
    try {
      if (!Constants.isMockMode) {
        final response = await http.get(
          Uri.parse('${Constants.apiUrl}/Reservations/my/$userId'),
          headers: Constants.headers,
        );
        if (response.statusCode == 200) {
          final List<dynamic> backendRes = jsonDecode(response.body);
          if (backendRes.isNotEmpty) return backendRes;
        }
      }
    } catch (_) {}

    // Local fallback
    final prefs = await SharedPreferences.getInstance();
    final String? storedRes = prefs.getString(_mockStorageKey);
    if (storedRes != null) {
      return jsonDecode(storedRes);
    }
    return [];
  }

  Future<bool> cancelReservation(String reservationId) async {
    try {
      if (!Constants.isMockMode) {
        final response = await http.post(
          Uri.parse('${Constants.apiUrl}/Reservations/$reservationId/cancel'),
          headers: Constants.headers,
        );
        if (response.statusCode >= 200 && response.statusCode < 300) return true;
      }
    } catch (_) {}

    // Local fallback
    final prefs = await SharedPreferences.getInstance();
    final String? storedRes = prefs.getString(_mockStorageKey);
    if (storedRes != null) {
      List<dynamic> localReservations = jsonDecode(storedRes);
      localReservations.removeWhere((res) => res['id'].toString() == reservationId);
      await prefs.setString(_mockStorageKey, jsonEncode(localReservations));
      return true;
    }
    return false;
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
