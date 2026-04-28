import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/auth.service.dart';

class ReviewListSheet extends StatelessWidget {
  final String ordueviName;
  final AuthService authService;

  const ReviewListSheet({
    super.key,
    required this.ordueviName,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppTheme.bgPrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '$ordueviName Yorumları',
            style: const TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rate_review_outlined, color: AppTheme.textMuted, size: 48),
                  SizedBox(height: 16),
                  Text('Henüz yorum yapılmamış.', style: TextStyle(color: AppTheme.textMuted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
