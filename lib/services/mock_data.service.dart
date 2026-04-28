import '../models/orduevi.model.dart';
import '../models/facility.model.dart';

class MockDataService {
  static List<Orduevi> get mockOrduevis => [
    Orduevi(
      id: "1",
      name: "Antalya Orduevi",
      location: "Konyaaltı, Antalya",
      imageUrl: "assets/orduevi.png",
      description: "Deniz manzaralı, geniş sosyal imkanlara sahip tesisimiz.",
      contactNumber: "0242 123 45 67",
      rating: 4.5,
      reviewCount: 12,
      lat: 36.8969,
      lng: 30.7133,
    ),
    Orduevi(
      id: "2",
      name: "Ankara Merkez Orduevi",
      location: "Kızılay, Ankara",
      imageUrl: "assets/orduevi.png",
      description: "Başkentin kalbinde, tüm ulaşım akslarına yakın.",
      contactNumber: "0312 987 65 43",
      rating: 4.9,
      reviewCount: 18,
      lat: 39.9208,
      lng: 32.8541,
    ),
    Orduevi(
      id: "3",
      name: "İstanbul Fenerbahçe Orduevi",
      location: "Kadıköy, İstanbul",
      imageUrl: "assets/orduevi.png",
      description: "Eşsiz boğaz manzarası ve kaliteli hizmet anlayışı.",
      contactNumber: "0216 555 44 33",
      rating: 4.7,
      reviewCount: 15,
      lat: 41.0082,
      lng: 28.9784,
    ),
    Orduevi(
      id: "4",
      name: "İzmir Kordon Orduevi",
      location: "Alsancak, İzmir",
      imageUrl: "assets/orduevi.png",
      rating: 4.8,
      reviewCount: 650,
      lat: 38.4333,
      lng: 27.1333,
    ),
    Orduevi(
      id: "5",
      name: "Ordu Merkez Orduevi",
      location: "Altınordu, Ordu",
      imageUrl: "assets/orduevi.png",
      rating: 4.3,
      reviewCount: 210,
      lat: 40.9862,
      lng: 37.8797,
    ),
    Orduevi(
      id: "6",
      name: "Eskişehir Orduevi",
      location: "Tepebaşı, Eskişehir",
      imageUrl: "assets/orduevi.png",
      rating: 4.6,
      reviewCount: 340,
      lat: 39.7767,
      lng: 30.5206,
    ),
    Orduevi(
      id: "7",
      name: "Bursa Orduevi",
      location: "Osmangazi, Bursa",
      imageUrl: "assets/orduevi.png",
      rating: 4.4,
      reviewCount: 280,
      lat: 40.1833,
      lng: 29.0667,
    ),
    Orduevi(
      id: "8",
      name: "Samsun Orduevi",
      location: "İlkadım, Samsun",
      imageUrl: "assets/orduevi.png",
      rating: 4.1,
      reviewCount: 190,
      lat: 41.2928,
      lng: 36.3313,
    ),
    Orduevi(
      id: "9",
      name: "Kayseri Orduevi",
      location: "Melikgazi, Kayseri",
      imageUrl: "assets/orduevi.png",
      rating: 4.2,
      reviewCount: 155,
      lat: 38.7312,
      lng: 35.4787,
    ),
  ];

  static List<Facility> mockFacilities(String ordueviId) => [
    Facility(
      id: "f1",
      name: "Erkek Kuaförü",
      type: "barber",
      isAppointmentBased: true,
      description: "Modern kesim ve bakım hizmetleri.",
      openingTime: "08:30",
      closingTime: "18:00",
      services: [
        FacilityService(name: "Saç Kesimi", price: 40.0),
        FacilityService(name: "Sakal Tıraşı", price: 20.0),
        FacilityService(name: "Cilt Bakımı", price: 100.0),
      ]
    ),
    Facility(
      id: "f2",
      name: "Seç - Al Lokanta",
      type: "restaurant",
      isAppointmentBased: false,
      description: "SABAH: 07:00 - 09:30\nÖĞLE: 12:00 - 14:00\nAKŞAM: 17:30 - 20:00\nPazar Günleri 09:00 - 13:00 Brunch (Geç Kahvaltı) hizmeti verilmektedir.",
      openingTime: "07:00",
      closingTime: "20:00",
      services: [
        // Çorbalar
        FacilityService(name: "Ezogelin Çorbası", price: 21.06, category: "ÇORBALAR"),
        // Sıcak Yemekler
        FacilityService(name: "Kuru Fasulye", price: 35.46, category: "SICAK YEMEKLER"),
        FacilityService(name: "Tavuk Haşlama", price: 65.77, category: "SICAK YEMEKLER"),
        FacilityService(name: "Karnıyarık", price: 197.92, category: "SICAK YEMEKLER"),
        // Pilav & Makarna
        FacilityService(name: "Şehriyeli Pirinç Pilavı", price: 24.77, category: "PİLAV & MAKARNA"),
        FacilityService(name: "Fırın Makarna", price: 32.83, category: "PİLAV & MAKARNA"),
        // Soğuklar
        FacilityService(name: "Cacık", price: 22.49, category: "SOĞUKLAR"),
        FacilityService(name: "Havuç Tarator", price: 20.59, category: "SOĞUKLAR"),
        FacilityService(name: "Haydari", price: 22.13, category: "SOĞUKLAR"),
        FacilityService(name: "Rus Salatası", price: 23.91, category: "SOĞUKLAR"),
        // Zeytinyağlılar
        FacilityService(name: "Zeytinyağlı Enginar", price: 32.95, category: "ZEYTİNYAĞLILAR"),
        FacilityService(name: "Zeytinyağlı Brüksel", price: 31.04, category: "ZEYTİNYAĞLILAR"),
        // Salatalar
        FacilityService(name: "Mevsim Salata", price: 18.29, category: "SALATALAR"),
        FacilityService(name: "Karışık Turşu", price: 10.37, category: "SALATALAR"),
        // Tatlılar
        FacilityService(name: "Sütlaç", price: 20.52, category: "TATLILAR"),
        FacilityService(name: "İrmik Helvası", price: 21.46, category: "TATLILAR"),
        FacilityService(name: "Kemalpaşa", price: 15.08, category: "TATLILAR"),
        FacilityService(name: "Revani", price: 34.37, category: "TATLILAR"),
      ],
      weeklyMenu: {
        "Pazartesi": ["Ezogelin Çorba", "Şehriyeli Pirinç Pilavı", "Fırın Makarna", "Kuru Fasulye", "Piliç Haşlama", "Karnıyarık"],
        "Salı": ["Mantar Çorbası", "Şehriyeli Bulgur Pilavı", "Peynirli Makarna", "Nohut Yemeği", "Piliç Meksika", "Macar Gulaş"],
        "Çarşamba": ["Mercimek Çorbası", "Nohutlu Pirinç Pilavı", "Salça Soslu Makarna", "Bezelye Yemeği", "Hindi Tandır", "Alanya Yahni"],
        "Perşembe": ["Tavuk Çorba", "Meyhane Pilavı", "Mantı", "Z.Y. Pırasa", "Mantarlı Piliç Sote", "Arnavut Ciğeri"],
        "Cuma": ["Düğün Çorbası", "Şehriyeli Pirinç Pilavı", "Ankara Tava", "Z.Yağlı Brokoli", "Ekşili Köfte", "Fırında Balık"],
        "Cumartesi": ["Alaca Çorbası", "Sade Pirinç Pilavı", "Peynirli Makarna", "Bamya Yemeği", "Piliç Kalçalı But", "Etli Patates Yemeği"],
        "Pazar": ["Tarhana Çorbası", "Bulgur Pilavı", "Tereyağlı Makarna", "Börülce Yemeği", "Soslu Baget", "Tas Kebap"],
      }
    ),
    Facility(
      id: "f3",
      name: "Yüzme Havuzu",
      type: "pool",
      isAppointmentBased: false,
      description: "Yarı olimpik açık havuz.",
      openingTime: "09:00",
      closingTime: "19:00",
    ),
    Facility(
      id: "f4",
      name: "Orkide Çay Bahçesi",
      type: "restaurant",
      isAppointmentBased: false,
      description: "Self servis hizmeti verilmektedir. Açık hava ferahlığı.",
      openingTime: "09:00",
      closingTime: "21:00",
      services: [
        // Yemekler
        FacilityService(name: "Hamburger", price: 131.46, category: "YEMEK"),
        FacilityService(name: "Tost Kaşarlı", price: 84.00, category: "YEMEK"),
        FacilityService(name: "Tost Karışık", price: 86.82, category: "YEMEK"),
        FacilityService(name: "Patates Kızartması (200 gr)", price: 30.54, category: "YEMEK"),
        // İçecekler
        FacilityService(name: "Ayran 330 ml", price: 15.68, category: "İÇECEK"),
        FacilityService(name: "Su 0.5 lt", price: 4.58, category: "İÇECEK"),
        FacilityService(name: "Soda Sade (Beypazarı)", price: 10.86, category: "İÇECEK"),
        FacilityService(name: "Soda Meyveli (Saka)", price: 11.46, category: "İÇECEK"),
        FacilityService(name: "Coca Cola", price: 23.49, category: "İÇECEK"),
        FacilityService(name: "Fanta / Sprite", price: 23.49, category: "İÇECEK"),
        FacilityService(name: "Capy Meyve Suyu", price: 31.48, category: "İÇECEK"),
        FacilityService(name: "Fuse Tea Soğuk Çay", price: 30.61, category: "İÇECEK"),
        FacilityService(name: "Limonata 300 ml", price: 14.25, category: "İÇECEK"),
        // Alkollü İçecekler
        FacilityService(name: "Efes Bira Kutu", price: 93.26, category: "ALKOLLÜ İÇECEK"),
        FacilityService(name: "Becks Cam Şişe", price: 101.38, category: "ALKOLLÜ İÇECEK"),
        FacilityService(name: "Bomanti Cam Şişe", price: 78.78, category: "ALKOLLÜ İÇECEK"),
        FacilityService(name: "Efes Belfast Cam Şişe", price: 97.13, category: "ALKOLLÜ İÇECEK"),
        FacilityService(name: "Efes Özel Seri Cam Şişe", price: 87.07, category: "ALKOLLÜ İÇECEK"),
        FacilityService(name: "Efes Extra Kutu", price: 148.71, category: "ALKOLLÜ İÇECEK"),
        // Atıştırmalıklar
        FacilityService(name: "Patos Cips Çeşitleri", price: 41.47, category: "ATIŞTIRMALIK"),
        FacilityService(name: "Antep Fıstığı 80-100 gr", price: 186.12, category: "ATIŞTIRMALIK"),
        FacilityService(name: "İç Fıstık 80-100 gr", price: 28.54, category: "ATIŞTIRMALIK"),
        FacilityService(name: "Leblebi Çeşitleri", price: 33.50, category: "ATIŞTIRMALIK"),
        FacilityService(name: "Kaju 80-100 gr", price: 68.24, category: "ATIŞTIRMALIK"),
        FacilityService(name: "Fındık Çeşitleri", price: 130.28, category: "ATIŞTIRMALIK"),
        FacilityService(name: "Badem Çeşitleri", price: 74.45, category: "ATIŞTIRMALIK"),
        // Sıcak İçecekler
        FacilityService(name: "Çay Küçük Bardak", price: 7.50, category: "SICAK İÇECEK"),
        FacilityService(name: "Çay Büyük Fincan", price: 10.00, category: "SICAK İÇECEK"),
        FacilityService(name: "Türk Kahvesi", price: 20.00, category: "SICAK İÇECEK"),
        FacilityService(name: "Espresso / Amerikano", price: 30.00, category: "SICAK İÇECEK"),
        FacilityService(name: "Latte / Cappucinno", price: 50.00, category: "SICAK İÇECEK"),
        FacilityService(name: "Mocca", price: 70.00, category: "SICAK İÇECEK"),
      ],
    ),
    Facility(
      id: "f5",
      name: "Kardelen Çay Bahçesi",
      type: "restaurant",
      isAppointmentBased: false,
      description: "Self servis hizmeti verilmektedir. Göl manzaralı dinlenme alanı.",
      openingTime: "09:00",
      closingTime: "19:00",
      services: [
        FacilityService(name: "Çay Küçük Bardak", price: 7.50, category: "İÇECEK"),
        FacilityService(name: "Türk Kahvesi", price: 20.00, category: "İÇECEK"),
      ]
    ),
  ];

  static List<dynamic> mockSlots(String facilityId) {
    return List.generate(10, (index) {
      final hour = 9 + index;
      return {
        "startTime": "2026-04-07T${hour.toString().padLeft(2, '0')}:00:00Z",
        "endTime": "2026-04-07T${hour.toString().padLeft(2, '0')}:30:00Z",
        "isAvailable": index % 3 != 0,
        "occupiedByUserId": index % 5 == 0 ? "omer_id" : null,
      };
    });
  }
}
