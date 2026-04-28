import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../utils/constants.dart';
import '../models/orduevi.model.dart';
import '../models/facility.model.dart';
import '../models/resource.model.dart';
import 'mock_data.service.dart';

class DataService {
  // Sistemdeki tüm orduevlerini API'den çeker
  Future<List<Orduevi>> getAllOrduevis() async {
    if (Constants.isMockMode) {
      await Future.delayed(const Duration(milliseconds: 800));
      return MockDataService.mockOrduevis;
    }
    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Orduevleri'),
        headers: Constants.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Orduevi.fromJson(json)).toList();
      } else {
        debugPrint('Orduevleri API Hatası: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Orduevleri çekilemedi: $e');
      return [];
    }
  }

  // Belirli bir orduevine ait tesisleri API'den çeker
  // GET /api/Reservations/facilities/{ordueviId}
  Future<List<Facility>> getFacilities(String ordueviId) async {
    if (Constants.isMockMode) {
      await Future.delayed(const Duration(milliseconds: 600));
      return MockDataService.mockFacilities(ordueviId);
    }
    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$ordueviId'),
        headers: Constants.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Facility.fromJson(json)).toList();
      } else {
        debugPrint('Tesisler API Hatası: ${response.statusCode} - ${response.body}');
        return [];
      }
    } catch (e) {
      print('Tesisler çekilemedi: $e');
      return [];
    }
  }

  // Bir tesisin hizmetlerini çeker
  // GET /api/Reservations/facilities/{facilityId}/services
  Future<List<dynamic>> getFacilityServices(String facilityId) async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$facilityId/services'),
        headers: Constants.headers,
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print('Hizmetler çekilemedi: $e');
      return [];
    }
  }

  // --- Admin İşlemleri (Orduevleri) ---

  Future<bool> createOrduevi(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Orduevleri'),
        headers: Constants.headers,
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // Orduevi Güncelle ✨ Yeni
  // PUT /api/Orduevleri/{id}
  Future<bool> updateOrduevi(String id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('${Constants.apiUrl}/Orduevleri/$id'),
        headers: Constants.headers,
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteOrduevi(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${Constants.apiUrl}/Orduevleri/$id'),
        headers: Constants.headers,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // --- Admin İşlemleri (Tesisler) ---

  // Yeni tesis oluştur
  // POST /api/Reservations/facilities
  Future<bool> createFacility(Map<String, dynamic> data) async {
    try {
      // bufferMinutes sabit 0 ayarlanıyor kural gereği
      data['bufferMinutes'] = 0;
      
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities'),
        headers: Constants.headers,
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // Tesis güncelle ✨ Yeni
  // PUT /api/Reservations/facilities/{id}
  Future<bool> updateFacility(String id, Map<String, dynamic> data) async {
    try {
      data['bufferMinutes'] = 0; // Sabit 0
      final response = await http.put(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$id'),
        headers: Constants.headers,
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // Tesis sil
  // DELETE /api/Reservations/facilities/{facilityId}
  Future<bool> deleteFacility(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$id'),
        headers: Constants.headers,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // --- Admin İşlemleri (Hizmetler) ---

  // Hizmet ekle
  // POST /api/Reservations/facilities/{facilityId}/services
  Future<bool> addService(String facilityId, Map<String, dynamic> data) async {
    try {
      data['bufferMinutes'] = 0; // Sabit 0
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$facilityId/services'),
        headers: Constants.headers,
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // Hizmet sil
  // DELETE /api/Reservations/facilities/{facilityId}/services/{serviceId}
  Future<bool> deleteService(String facilityId, String serviceId) async {
    try {
      final response = await http.delete(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$facilityId/services/$serviceId'),
        headers: Constants.headers,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  // --- Admin İşlemleri (Kaynaklar) ---

  // Tesise Ait Kaynakları Listele
  // GET /api/Reservations/facilities/{facilityId}/resources
  Future<List<FacilityResource>> getResources(String facilityId) async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$facilityId/resources'),
        headers: Constants.headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => FacilityResource.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Kaynak Ekle
  // POST /api/Reservations/facilities/{facilityId}/resources
  Future<bool> addResource(String facilityId, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$facilityId/resources'),
        headers: Constants.headers,
        body: jsonEncode(data),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // Kaynak Sil
  // DELETE /api/Reservations/facilities/{facilityId}/resources/{resourceId}
  Future<bool> deleteResource(String facilityId, String resourceId) async {
    try {
      final response = await http.delete(
        Uri.parse('${Constants.apiUrl}/Reservations/facilities/$facilityId/resources/$resourceId'),
        headers: Constants.headers,
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }
}
