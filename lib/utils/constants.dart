import 'dart:io' show Platform;

class Constants {
  // Using 10.0.2.2 for Android Emulator to reach localhost.
  static String get apiUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000/api';
    } else {
      return 'http://localhost:5000/api';
    }
  }
}
