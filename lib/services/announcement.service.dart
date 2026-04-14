import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/announcement.model.dart';

class AnnouncementService {
  Future<List<Announcement>> getAnnouncements() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.apiUrl}/Announcements'),
        headers: Constants.headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => Announcement.fromJson(e)).toList();
      }
      return _mockAnnouncements();
    } catch (_) {
      return _mockAnnouncements();
    }
  }

  static final List<Announcement> _baseAnnouncements = [
    Announcement(
      id: '1',
      title: '🎉 Ramazan Bayramı Özel Programı',
      body: 'Değerli Üyelerimiz ve Misafirlerimiz,\n\nYaklaşan Ramazan Bayramı vesilesiyle tesislerimizde uygulanacak olan özel çalışma programı belli olmuştur. Bayram süresince (10-12 Nisan) tüm tesislerimiz, kıymetli aile bireylerine ve yakınlarına da tam kapasite hizmet vermeye devam edecektir.\n\nÖzellikle restoran bölümümüzde bayrama özel fix menü uygulaması yapılacak olup, rezervasyon işlemlerinizi uygulamanın ana menüsünden erken yaptırmanız rica olunur. Havuz ve spor salonu kullanım saatleri bayram tatili boyunca esnetilmiş olup, kapanış saati 23:00 olarak güncellenmiştir.',
      type: AnnouncementType.event,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      isPinned: true,
    ),
    Announcement(
      id: '2',
      title: '⚠️ Kuaför Bakım Duyurusu',
      body: 'Saygıdeğer Misafirler,\n\nErkek Kuaförü salonumuz, 14-16 Nisan tarihleri arasında yapılacak olan planlı yenileme ve hijyen standardı rehabilitasyon çalışmaları kapsamında 3 gün süreyle kapalı olacaktır.\n\nBu süre zarfında randevusu olan üyelerimizin mağdur olmamaları adına randevuları otomatik olarak iptal edilmiş ve tarafınıza ayrıca SMS bilgilendirmesi yapılmıştır. Çalışmalar tamamlandığında çok daha ferah, yeni mobilyalarla donatılmış ve daha hijyenik bir ortamda hizmetinizde olacağız. Anlayışınız ve sabrınız için teşekkür ederiz.',
      type: AnnouncementType.warning,
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    Announcement(
      id: '3',
      title: 'Yüzme Havuzu Sezonu Başladı',
      body: 'Bahar mevsiminin gelmesi ve havaların ısınmasıyla birlikte açık yüzme havuzumuz 1 Nisan itibariyle hizmet vermeye başlamıştır!\n\nHavuz suyu sıcaklığımız standart 26 dereceye sabitlenmiş olup, tüm su analiz ve kimyasal uygunluk raporları Sağlık Bakanlığı standartlarında haftalık olarak kontrol edilmektedir. Hafta içi: 08:00 - 19:00, Hafta sonu: 09:00 - 18:00 saatlerinde havuzdan randevusuz olarak faydalanabilirsiniz. Lütfen bone kullanımının zorunlu olduğunu unutmayınız.',
      type: AnnouncementType.info,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Announcement(
      id: '4',
      title: '🚨 Kapsamlı Tatbikat ve Otopark Kısıtlaması',
      body: 'Güvenlik birimlerimiz tarafından 24 Nisan Perşembe günü geniş binalar ve tesis genelinde tahliye ve olağanüstü durum tatbikatı icra edilecektir.\n\nTatbikat süresince, özellikle B Blok ve ana nizamiyedeki otopark alanları geçici araç tahliyesine tabi tutulacaktır. Meydana gelebilecek anlık aksaklıklar için güvenlik personellerimizin yönlendirmelerine uymanız hayati önem arz etmektedir. Söz konusu çalışmalar yaklaşık 2 saat sürecektir.',
      type: AnnouncementType.urgent,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Announcement(
      id: '5',
      title: 'Yeni Tenis Kortları Hakkında',
      body: 'Spor kompleksimize değer katacak 2 adet standart ölçülerdeki açık hava sert zemin tenis kortunun yapım çalışmalarında sona yaklaşılmıştır.\n\nYapım aşamasının Mayıs ayının son haftasında tamamlanması, kuruyan akrilik zemin boyalarının ardından Haziran ayının ilk haftası hizmetinize sunulması planlanmaktadır. Kortlar için raket ve top kiralama hizmeti yönetim ofisi tarafından ayrıca duyurulacaktır. Spor dolu günler dileriz.',
      type: AnnouncementType.info,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];

  List<Announcement> _mockAnnouncements() {
    final list = List<Announcement>.from(_baseAnnouncements);
    list.sort((a, b) {
      // Önce sabitlenmiş (pinned) olanlar her zaman en üstte kalsın
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      // Kalanları tarihe göre (en yeni en üstte) sırala
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }
}
