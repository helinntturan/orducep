import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../utils/constants.dart';
import 'mock_data.service.dart';

class ReservationService {
  // Müsait Slotları Getir
  // GET /api/Reservations/slots/{facilityId}/{date}
  Future<List<dynamic>> getSlots(String facilityId, DateTime date, {String? serviceId}) async {
    if (Constants.isMockMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      return MockDataService.mockSlots(facilityId);
    }
    
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      var url = '${Constants.apiUrl}/Reservations/slots/$facilityId/$dateStr';
      if (serviceId != null) {
        url += '?serviceId=$serviceId';
      }
      
      final response = await http.get(Uri.parse(url), headers: Constants.headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Slot Kilitle
  // POST /api/Reservations/lock
  Future<Map<String, dynamic>?> lockSlot(Map<String, dynamic> lockData) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Reservations/lock'),
        headers: Constants.headers,
        body: jsonEncode(lockData),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Randevu Onayla
  // POST /api/Reservations/confirm
  Future<bool> confirmReservation(Map<String, dynamic> confirmData) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Reservations/confirm'),
        headers: Constants.headers,
        body: jsonEncode(confirmData),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // Randevularımı Getir
  // GET /api/Reservations/my-reservations?userId=KULLANICI-ID
  Future<List<dynamic>> getMyReservations(String userId) async {
    if (Constants.isMockMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      return [
        {
          "id": "res_1", 
          "facilityName": "Kuaför (Erkek)", 
          "ordueviName": "Ordu Orduevi", 
          "date": "21.04.2024",
          "startTime": DateTime.now().add(const Duration(days: 1)).toIso8601String(), 
          "status": "confirmed"
        },
      ];
    }

    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Reservations/my-reservations?userId=$userId'),
        headers: Constants.headers,
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Randevu İptal Et
  // PUT /api/Reservations/cancel/{reservationId}?userId=KULLANICI-ID
  Future<bool> cancelReservation(String reservationId, String userId) async {
    try {
      final response = await http.put(
        Uri.parse('${Constants.apiUrl}/Reservations/cancel/$reservationId?userId=$userId'),
        headers: Constants.headers,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // Müsaitlik Takvimi
  // GET /api/Reservations/facilities/{facilityId}/availability-calendar?startDate=2026-04-18&endDate=2026-05-18
  Future<Map<String, dynamic>> getAvailabilityCalendar(String facilityId, String startDate, String endDate) async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$facilityId/availability-calendar?startDate=$startDate&endDate=$endDate'),
        headers: Constants.headers,
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  String formatTime(String? isoString) {
    if (isoString == null) return '--:--';
    try {
      final dt = DateTime.parse(isoString);
      return DateFormat('HH:mm').format(dt);
    } catch (e) {
      return '--:--';
    }
  }

  String formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy').format(date);
  }
}
