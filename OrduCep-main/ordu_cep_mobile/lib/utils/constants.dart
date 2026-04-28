
class Constants {
  // Mock Mode: Backend kapalıyken test verileriyle çalışmak için true yapın
  static const bool isMockMode = false; 

  // CANLI: https://orducep-backend.onrender.com/api  ← Şu an bu kullanılıyor
  // WEB TARAYICI: http://localhost:5000/api
  // ANDROID EMULATOR: http://10.0.2.2:5000/api
  static const String apiUrl = 'https://orducep-backend.onrender.com/api';

  // Standart header'lar
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
