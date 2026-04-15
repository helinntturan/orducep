import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import '../utils/theme.dart';
import '../models/facility.model.dart';

class HomeScreen extends StatelessWidget {
  final String ordueviName;
  final String userName;
  final List<Facility> facilities;
  final Function(String) onFacilitySelected;

  const HomeScreen({
    super.key,
    required this.ordueviName,
    required this.userName,
    required this.facilities,
    required this.onFacilitySelected,
  });

  static const _typeIcons = {
    'barber': Icons.content_cut,
    'restaurant': Icons.restaurant,
    'pool': Icons.pool,
    'gym': Icons.fitness_center,
    'health': Icons.local_hospital_outlined,
    'spa': Icons.spa_outlined,
  };

  static const _typeColors = {
    'barber': Color(0xFF8B5CF6),
    'restaurant': Color(0xFFF59E0B),
    'pool': Color(0xFF06B6D4),
    'gym': Color(0xFF10B981),
    'health': Color(0xFFEF4444),
    'spa': Color(0xFFEC4899),
  };

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Günaydın' : hour < 18 ? 'İyi Günler' : 'İyi Akşamlar';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Hero Banner ───────────────────────────────────────
          FadeInDown(
            duration: const Duration(milliseconds: 600),
            child: Container(
              margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A2744), Color(0xFF0F172A)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.gold.withAlpha(60)),
                boxShadow: [
                  BoxShadow(color: AppTheme.gold.withAlpha(15), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$greeting, $userName 👋',
                          style: const TextStyle(color: AppTheme.gold, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ordueviName,
                          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _StatChip(icon: Icons.grid_view, label: '${facilities.length} Tesis'),
                            const SizedBox(width: 8),
                            const _StatChip(icon: Icons.check_circle_outline, label: 'Aktif'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withAlpha(20),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.gold.withAlpha(50)),
                    ),
                    child: const Icon(Icons.military_tech, color: AppTheme.gold, size: 32),
                  ),
                ],
              ),
            ),
          ),

          // ─── Hızlı Erişim Tesisler ─────────────────────────────
          if (facilities.isNotEmpty) ...[
            FadeInDown(
              delay: const Duration(milliseconds: 100),
              duration: const Duration(milliseconds: 600),
              child: const Padding(
                padding: EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: Text('Hızlı Erişim', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              ),
            ),
            SizedBox(
              height: 104,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: facilities.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) {
                  final f = facilities[i];
                  final color = _typeColors[f.type] ?? AppTheme.gold;
                  final icon = _typeIcons[f.type] ?? Icons.room_service_outlined;
                  return FadeInLeft(
                    delay: Duration(milliseconds: 80 * i),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onFacilitySelected(f.id);
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: color.withAlpha(25),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: color.withAlpha(60)),
                            ),
                            child: Icon(icon, color: color, size: 28),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: 68,
                            child: Text(
                              f.name,
                              style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary, height: 1.3),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else
            const _EmptyFacilitiesCard(),

          // ─── Bilgi Kartları ────────────────────────────────────
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            duration: const Duration(milliseconds: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: _InfoCard(
                icon: Icons.access_time,
                title: 'Çalışma Saatleri',
                value: 'Haftanın her günü: 08:00 - 22:00',
                color: AppTheme.gold,
              ),
            ),
          ),

          // ─── Hakkımızda ────────────────────────────────────────
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            duration: const Duration(milliseconds: 600),
            child: Container(
              margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.gold, size: 18),
                      SizedBox(width: 8),
                      Text('Hakkımızda', style: TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'OrduCep altyapısı; askeri sosyal tesislerin değerli misafirlerine ve hak sahibi personeline en yüksek standartlarda, modern ve dijital bir deneyim sunmak amacıyla özel olarak tasarlanmıştır.\n\nAkıllı sistemimiz üzerinden restoran, kuaför veya spor salonu gibi pek çok hizmet biriminden saniyeler içinde randevu alabilir, dijital cüzdanınızla peşinatsız ödeme yapabilir ve kampüs duyurularını anlık takip edebilirsiniz. Güvenilir ve yenilikçi hizmet anlayışımızla daima yanınızdayız.',
                    style: TextStyle(color: AppTheme.textSecondary, height: 1.6, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),

          // ─── SSS ───────────────────────────────────────────────
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            duration: const Duration(milliseconds: 600),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 8),
              child: Text('Sıkça Sorulan Sorular', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            ),
          ),
          ..._buildFAQs().map((item) => FadeInUp(
            delay: const Duration(milliseconds: 450),
            child: _FAQItem(question: item[0], answer: item[1]),
          )),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  List<List<String>> _buildFAQs() => [
    [
      'Tesis girişlerinde uygulamayı kullanabilir miyim?', 
      'Evet. "Profilim" sayfanızda yakında eklenecek olan dijital Karekod (QR) bileti okutularak nizamiyelerden ve tesis içi turnikelerden en hızlı şekilde geçiş yapabilirsiniz.'
    ],
    [
      'Aile bireylerim benim hesabımdan işlem yapabilir mi?', 
      'Hayır, güvenlik kuralları gereği birinci derece aile bireyleri, sisteme tanımlı kendi T.C. kimlik numaraları ve onlara ait bağımsız şifrelerle uygulamaya girip işlem yapmalıdır.'
    ],
    [
      'Aldığım hizmet randevusunu iptal etmezsem ne olur?', 
      'Randevu saatine en geç 2 saat kala iptal edilmeyen rezervasyonlar sistemde otomatik "Gelmedi (No-Show)" olarak işlenir ve hesabınıza 24 saatlik geçici kısıtlama uygulanabilir.'
    ],
    [
      'Kredi kartı ile Online ödemeler güvenli mi?', 
      'Kesinlikle. Uygulamamızdaki tüm kredi kartı ödemeleri, uluslararası güvenlik standartlarına (PCI-DSS) sahip Stripe altyapısıyla şifrelenerek 3D Secure onaylı gerçekleşmektedir.'
    ],
    [
      'Toplu organizasyonlar (Düğün) için randevu alabilir miyim?', 
      'Düğün, nişan ve resepsiyon gibi geniş katılımlı organizasyonlar yönetici ön onayı gerektirdiği için mobil uygulama üzerinden alınamaz. Lütfen halkla ilişkiler ofisini arayınız.'
    ],
  ];
}

// ─── Yardımcı Widget'lar ─────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.gold.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.gold),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.gold, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback? onTap;
  const _InfoCard({required this.icon, required this.title, required this.value, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                  Text(value, style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFacilitiesCard extends StatelessWidget {
  const _EmptyFacilitiesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.domain_disabled_outlined, size: 48, color: AppTheme.textMuted),
            SizedBox(height: 12),
            Text('Bu orduevine ait tesis bulunamadı.', style: TextStyle(color: AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _FAQItem extends StatelessWidget {
  final String question;
  final String answer;
  const _FAQItem({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border.withAlpha(128)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(question, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
          iconColor: AppTheme.gold,
          collapsedIconColor: AppTheme.textSecondary,
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          children: [
            Text(answer, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
