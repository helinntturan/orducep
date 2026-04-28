import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/auth.service.dart';

class ContactScreen extends StatelessWidget {
  final AuthService authService;
  final String ordueviId;
  final String ordueviName;

  const ContactScreen({
    super.key,
    required this.authService,
    required this.ordueviId,
    required this.ordueviName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ordueviName,
              style: const TextStyle(color: AppTheme.gold, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'İletişim & Destek',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 32),
            _buildContactItem(Icons.phone, 'Telefon', '+90 (312) 123 45 67'),
            _buildContactItem(Icons.email, 'E-posta', 'destek@orducep.com'),
            _buildContactItem(Icons.location_on, 'Adres', 'Ordu, Türkiye'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.support_agent),
                label: const Text('BİZE ULAŞIN'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppTheme.gold, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
