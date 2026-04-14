import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import 'login_screen.dart';
import '../services/auth.service.dart';

class OnboardingScreen extends StatefulWidget {
  final AuthService authService;
  const OnboardingScreen({super.key, required this.authService});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() => isLastPage = index == 2);
            },
            children: [
              _buildPage(
                image: 'assets/logo.png', // Logo for first page
                title: 'ORDUCEP\'E HOŞ GELDİNİZ',
                subtitle: 'TSK personeli ve yakınları için modernize edilmiş sosyal tesis yönetim sistemi.',
              ),
              _buildPage(
                icon: Icons.calendar_month_outlined,
                title: 'KOLAY RANDEVU',
                subtitle: 'Sıra beklemeden, dilediğiniz tesisten dilediğiniz saate randevu alın.',
              ),
              _buildPage(
                icon: Icons.notifications_active_outlined,
                title: 'ANLIK DUYURULAR',
                subtitle: 'Tesislerdeki tüm etkinlik ve duyurulardan anında haberdar olun.',
              ),
            ],
          ),
          
          // Navigation UI
          Container(
            alignment: const Alignment(0, 0.85),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => _controller.jumpToPage(2),
                  child: const Text('ATLA', style: TextStyle(color: AppTheme.textMuted)),
                ),
                SmoothPageIndicator(
                  controller: _controller,
                  count: 3,
                  effect: const ExpandingDotsEffect(
                    activeDotColor: AppTheme.gold,
                    dotColor: AppTheme.border,
                    dotHeight: 8,
                    dotWidth: 8,
                  ),
                ),
                isLastPage 
                ? TextButton(
                    onPressed: () async {
                      HapticFeedback.mediumImpact();
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('showOnboarding', false);
                      if (!mounted) return;
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)));
                    },
                    child: const Text('BAŞLA', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                  )
                : TextButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _controller.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
                    },
                    child: const Text('İLERİ', style: TextStyle(color: AppTheme.gold)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage({String? image, IconData? icon, required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeInDown(
            duration: const Duration(milliseconds: 800),
            child: image != null 
              ? Image.asset(image, height: 160)
              : Icon(icon, size: 140, color: AppTheme.gold),
          ),
          const SizedBox(height: 48),
          FadeInUp(
            duration: const Duration(milliseconds: 800),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
