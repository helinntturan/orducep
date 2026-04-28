import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hoş Geldin,',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 13, letterSpacing: 1.1),
                  ),
                  Text(
                    userName,
                    style: const TextStyle(
                      color: AppTheme.gold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            ordueviName,
            style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bugün sizin için ne yapabiliriz?',
            style: TextStyle(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 32),
          _buildQuickAccess(context),
        ],
      ),
    );
  }

  Widget _buildQuickAccess(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildCard(Icons.restaurant, 'Tesisler', () => onFacilitySelected('all')),
        _buildCard(Icons.event, 'Randevularım', () {}),
        _buildCard(Icons.announcement, 'Duyurular', () {}),
        _buildCard(Icons.person, 'Profilim', () {}),
      ],
    );
  }

  Widget _buildCard(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.gold, size: 32),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
