import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../utils/theme.dart';

class HomeScreen extends StatefulWidget {
  final String ordueviName;
  final List<dynamic> facilities;
  final Function(String) onFacilitySelected;

  const HomeScreen({
    super.key, 
    required this.ordueviName, 
    required this.facilities,
    required this.onFacilitySelected,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    String videoAsset = widget.ordueviName.contains('Antalya') ? 'assets/antalya.mp4' : 'assets/orduevleri.mp4';
    _controller = VideoPlayerController.asset(videoAsset)
      ..initialize().then((_) {
        setState(() {
          _initialized = true;
          _controller.setLooping(true);
          _controller.setVolume(0); // Muted by default for premium feel
          _controller.play();
        });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${widget.ordueviName}'ne Hoşgeldiniz", 
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 24),
          
          // Video Player Section
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.gold.withOpacity(0.3), width: 1),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: _initialized 
              ? AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                )
              : const Center(child: CircularProgressIndicator(color: AppTheme.gold)),
          ),
          
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Hakkımızda', style: TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text(
                  "Orduevimiz; Türkiye'nin en seçkin sosyal tesisleri arasında yer almakta olup, değerli askeri personelimize ve misafirlerimize en üst düzeyde hizmet sunmaktadır.",
                  style: TextStyle(color: AppTheme.textSecondary, height: 1.5, fontSize: 14),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Yüksek standartları ve modern donanımıyla örnek teşkil eden tesislerimizde sevdiklerinizle kaliteli vakit geçirebilir, lüks ve konforu bir arada deneyimleyebilirsiniz.",
                  style: TextStyle(color: AppTheme.textSecondary, height: 1.5, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildFAQSection(),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildFAQSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sıkça Sorulan Sorular', 
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.gold),
        ),
        const SizedBox(height: 16),
        _buildFAQItem(
          'Nasıl randevu alabilirim?',
          'Alt menüdeki "Tesisler" sekmesine giderek dilediğiniz birimi seçebilir ve uygun saat dilimlerini görüntüleyerek anında randevu oluşturabilirsiniz.',
        ),
        _buildFAQItem(
          'Kimler orduevi tesislerinden faydalanabilir?',
          'Türk Silahlı Kuvvetleri personeli, emeklileri ve onaylı hak sahibi aile bireyleri tesislerimizden faydalanabilir. Girişte kimlik kontrolü yapılmaktadır.',
        ),
        _buildFAQItem(
          'Randevumu iptal edebilir miyim?',
          'Evet, "Profilim" sayfasındaki "Randevularım" bölümünden mevcut randevularınızı görüntüleyebilir ve dilediğinizde iptal edebilirsiniz.',
        ),
        _buildFAQItem(
          'Tesislerin çalışma saatleri nedir?',
          'Her tesisin çalışma saati kendi detay sayfasında belirtilmiştir. Genel olarak tesislerimiz 08:00 - 22:00 saatleri arasında hizmet vermektedir.',
        ),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border.withOpacity(0.5)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(question, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
          iconColor: AppTheme.gold,
          collapsedIconColor: AppTheme.textSecondary,
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(
              answer,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
