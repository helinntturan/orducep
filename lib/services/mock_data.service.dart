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
      contactNumber: "0242 123 45 67"
    ),
    Orduevi(
      id: "2",
      name: "Ankara Merkez Orduevi",
      location: "Kızılay, Ankara",
      imageUrl: "assets/orduevi.png",
      description: "Başkentin kalbinde, tüm ulaşım akslarına yakın.",
      contactNumber: "0312 987 65 43"
    ),
    Orduevi(
      id: "3",
      name: "İstanbul Fenerbahçe Orduevi",
      location: "Kadıköy, İstanbul",
      imageUrl: "assets/orduevi.png",
      description: "Eşsiz boğaz manzarası ve kaliteli hizmet anlayışı.",
      contactNumber: "0216 555 44 33"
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
      description: "Sabah: 07:00-09:30 | Öğle: 12:00-14:00 | Akşam: 17:30-20:00\nPazar günleri 09:00-13:00 arası Brunch (Geç Kahvaltı) icra edilecektir.",
      openingTime: "07:00",
      closingTime: "20:00",
      services: [
        // Çorbalar
        FacilityService(name: "Ezogelin Çorbası", price: 30.0),
        FacilityService(name: "Mantar Çorbası", price: 35.0),
        FacilityService(name: "Düğün Çorbası", price: 35.0),
        FacilityService(name: "Alaca Çorbası", price: 35.0),
        // Ana Yemekler
        FacilityService(name: "Karnıyarık", price: 110.0),
        FacilityService(name: "Kuru Fasulye", price: 75.0),
        FacilityService(name: "Piliç Haşlama", price: 90.0),
        FacilityService(name: "Tas Kebap", price: 140.0),
        FacilityService(name: "Arnavut Ciğeri", price: 125.0),
        FacilityService(name: "Soslu Baget", price: 95.0),
        FacilityService(name: "Macar Gulaş", price: 135.0),
        // Pilav & Makarnalar
        FacilityService(name: "Şehriyeli Pirinç Pilavı", price: 40.0),
        FacilityService(name: "Şehriyeli Bulgur Pilavı", price: 40.0),
        FacilityService(name: "Fırın Makarna", price: 50.0),
        FacilityService(name: "Peynirli Makarna", price: 50.0),
      ]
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
