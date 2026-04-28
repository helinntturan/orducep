import 'package:flutter/material.dart';
import '../utils/theme.dart';

enum ErrorType { network, general, empty }

class ErrorStateWidget extends StatelessWidget {
  final ErrorType type;
  final VoidCallback onRetry;

  const ErrorStateWidget({
    super.key,
    required this.type,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             Icon(
              type == ErrorType.network ? Icons.wifi_off : Icons.error_outline,
              size: 64,
              color: AppTheme.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              type == ErrorType.network ? 'Bağlantı Hatası' : 'Bir Hata Oluştu',
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Lütfen internet bağlantınızı kontrol edip tekrar deneyiniz.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}
