import 'package:flutter/material.dart';
import '../utils/theme.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notifications_active, color: AppTheme.gold, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Duyuru #${index + 1}',
                      style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    const Text('20.04.2024', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Orduevimiz bünyesinde yeni açılan Orkide Çay Bahçesi tüm personelimiz ve aileleri için hizmete girmiştir.',
                  style: TextStyle(color: AppTheme.textPrimary, height: 1.5),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
