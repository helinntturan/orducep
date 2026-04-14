import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/orduevi.model.dart';
import '../models/facility.model.dart';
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
      }
      return [];
    } catch (e) {
      print('Orduevleri çekilemedi: $e');
      return [];
    }
  }

  // Belirli bir orduevine ait tesisleri API'den çeker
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
      }
      return [];
    } catch (e) {
      print('Tesisler çekilemedi: $e');
      return [];
    }
  }
}
