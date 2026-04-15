import 'package:flutter/material.dart';
import '../utils/theme.dart';

enum ErrorType { network, server, notFound, empty, generic }

class ErrorStateWidget extends StatelessWidget {
  final ErrorType type;
  final String? message;
  final VoidCallback? onRetry;

  const ErrorStateWidget({
    super.key,
    this.type = ErrorType.generic,
    this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final data = _getData();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: data['color'].withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(data['icon'], size: 44, color: data['color']),
            ),
            const SizedBox(height: 24),
            Text(
              data['title'],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message ?? data['subtitle'],
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Tekrar Dene'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getData() {
    switch (type) {
      case ErrorType.network:
        return {
          'icon': Icons.wifi_off_rounded,
          'color': AppTheme.warning,
          'title': 'İnternet Bağlantısı Yok',
          'subtitle': 'Lütfen internet bağlantınızı kontrol edip tekrar deneyin.',
        };
      case ErrorType.server:
        return {
          'icon': Icons.cloud_off_rounded,
          'color': AppTheme.danger,
          'title': 'Sunucu Hatası',
          'subtitle': 'Sunucuya ulaşılamıyor. Lütfen daha sonra tekrar deneyin.',
        };
      case ErrorType.notFound:
        return {
          'icon': Icons.search_off_rounded,
          'color': AppTheme.textMuted,
          'title': 'Sonuç Bulunamadı',
          'subtitle': 'Aradığınız kriterlere uygun içerik bulunamadı.',
        };
      case ErrorType.empty:
        return {
          'icon': Icons.inbox_outlined,
          'color': AppTheme.textMuted,
          'title': 'Henüz İçerik Yok',
          'subtitle': 'Burada gösterilecek bir şey yok.',
        };
      case ErrorType.generic:
        return {
          'icon': Icons.error_outline_rounded,
          'color': AppTheme.danger,
          'title': 'Bir Hata Oluştu',
          'subtitle': 'Beklenmedik bir hata oluştu. Lütfen tekrar deneyin.',
        };
    }
  }
}
