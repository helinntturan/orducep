import 'dart:io' show Platform;

class Constants {
  // Mock Mode: Backend kapalıyken test verileriyle çalışmak için true yapın
  static const bool isMockMode = false; 

  static const String apiUrl = 'https://orducep-backend.onrender.com/api';

  // Standart header'lar
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
