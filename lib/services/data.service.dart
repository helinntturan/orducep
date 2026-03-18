import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class DataService {
  Future<List<dynamic>> getAllOrduevis() async {
    return [
      {
        'id': '1',
        'name': 'Antalya Orduevi',
        'location': 'Konyaaltı, Antalya',
        'imageUrl': 'assets/orduevi.png',
      },
      {
        'id': '3',
        'name': 'Ankara Orduevi (Mehmetçik)',
        'location': 'Etimesgut, Ankara',
        'imageUrl': 'assets/restaurant.png',
      }
    ];
  }

  Future<List<dynamic>> getFacilities(String ordueviId) async {
    if (ordueviId == '1') {
      // Antalya Orduevi Facilities
      return [
        {
          'id': '101',
          'name': 'Antalya Askeri Gazino - Lokanta',
          'type': 'restaurant',
          'isAppointmentBased': true,
          'desc': 'Sabah: 07:00-09:30, Öğle: 12:00-14:00, Akşam: 17:30-20:00. Pazar günü Brunch (09:00-13:00) mevcuttur.',
          'hours': {
            'weekdayOpen': '07:00',
            'weekdayClose': '20:00',
          },
          'services': [
            {'name': 'Ezogelin Çorba', 'price': 21.06},
            {'name': 'Kuru Fasulye', 'price': 35.46},
            {'name': 'Tavuk Haşlama', 'price': 65.77},
            {'name': 'Karnıyarık', 'price': 197.92},
            {'name': 'Şehriyeli Pirinç Pilavı', 'price': 24.77},
            {'name': 'Fırın Makarna', 'price': 32.83},
            {'name': 'Sütlaç', 'price': 20.52},
            {'name': 'İrmik Helvası', 'price': 21.46},
            {'name': 'Kemalpaşa', 'price': 15.08},
            {'name': 'Revani', 'price': 34.37},
          ]
        },
        {
          'id': '102',
          'name': 'Güneş Pastanesi',
          'type': 'pastry',
          'isAppointmentBased': false,
          'desc': 'Açılış: 10:00 - Kapanış: 21:30. (15:00-15:30 Mola Saatleridir).',
          'hours': {
            'weekdayOpen': '10:00',
            'weekdayClose': '21:30',
          },
          'services': [
            {'name': 'Cevizli Baklava (KG)', 'price': 310.21},
            {'name': 'Antep Fıstıklı Baklava (KG)', 'price': 817.80},
            {'name': 'Soğuk Baklava (KG)', 'price': 394.80},
            {'name': 'Dilim Karaorman Meyveli Pasta', 'price': 69.09},
            {'name': 'Dilim Tramisu Pasta', 'price': 69.09},
            {'name': 'Dilim Çikolatalı Pasta', 'price': 71.91},
            {'name': 'Profiterol (Adet)', 'price': 56.40},
            {'name': 'Sütlaç (Adet)', 'price': 49.35},
            {'name': 'Su 0.5 LT', 'price': 4.58},
            {'name': 'Türk Kahvesi', 'price': 20.00},
            {'name': 'Çay Büyük Fincan', 'price': 10.00},
            {'name': 'Bitki Çayı', 'price': 10.00},
            {'name': 'Espresso / Americano', 'price': 30.00},
            {'name': 'Latte / Cappuccino', 'price': 50.00},
          ]
        },
        {
          'id': '104',
          'name': 'Antalya Erkek Berberi',
          'type': 'berber',
          'isAppointmentBased': true,
          'desc': 'Antalya Orduevi bünyesinde profesyonel berber hizmeti.',
          'hours': {
            'weekdayOpen': '08:00',
            'weekdayClose': '18:00',
          },
          'services': [
            {'name': 'Saç Kesimi', 'price': 60.00},
            {'name': 'Sakal Tıraşı', 'price': 30.00},
          ]
        },
        {
          'id': '105',
          'name': 'Serap Kadın Kuaförü',
          'type': 'hairdresser',
          'isAppointmentBased': true,
          'desc': '30 Yıllık Tecrübe | Yüzlerce Yetişen Usta. Profesyonel saç tasarım ve bakım merkezi.',
          'hours': {
            'weekdayOpen': '08:30',
            'weekdayClose': '19:30',
          },
          'services': [
            {'name': 'Saç Kesimi', 'price': 288.00},
            {'name': 'Fön (Düz) Kısa', 'price': 108.00},
            {'name': 'Saç Boyama (Normal)', 'price': 540.00},
            {'name': 'Perma (Normal)', 'price': 900.00},
            {'name': 'Gelin Saçı', 'price': 2700.00},
            {'name': 'Makyaj (Normal)', 'price': 270.00},
            {'name': 'Kaş & Bıyık', 'price': 108.00},
            {'name': 'Tırnak Bakım (Oje)', 'price': 150.00},
          ]
        }
      ];
    } else if (ordueviId == '3') {
      // Ankara Orduevi (Mehmetçik) Facilities
      return [
        {
          'id': '301',
          'name': 'Mehmetçik Parkı Kafe',
          'type': 'restaurant',
          'isAppointmentBased': false,
          'desc': 'Ankara Mehmetçik Parkı içerisinde huzurlu bir dinlenme alanı.',
          'hours': {
            'weekdayOpen': '09:00',
            'weekdayClose': '22:00',
          },
          'services': [
            {'name': 'Çay', 'price': 5.00},
            {'name': 'Simit', 'price': 10.00},
          ]
        },
        {
          'id': '302',
          'name': 'Şelale Pide Salonu',
          'type': 'restaurant',
          'isAppointmentBased': true,
          'desc': 'Meşhur Karadeniz pideleri.',
          'hours': {
            'weekdayOpen': '11:00',
            'weekdayClose': '21:00',
          },
          'services': [
            {'name': 'Kıymalı Pide', 'price': 85.00},
            {'name': 'Kuşbaşılı Pide', 'price': 95.00},
          ]
        }
      ];
    }
    return [];
  }
}
