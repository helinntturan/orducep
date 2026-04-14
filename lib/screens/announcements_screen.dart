import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../models/announcement.model.dart';
import '../services/announcement.service.dart';
import '../utils/theme.dart';
import '../widgets/error_state_widget.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final AnnouncementService _service = AnnouncementService();
  List<Announcement> _announcements = [];
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() { _loading = true; _hasError = false; });
    try {
      final data = await _service.getAnnouncements();
      if (mounted) setState(() { _announcements = data; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _hasError = true; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.gold,
      backgroundColor: AppTheme.bgCard,
      onRefresh: _load,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : _hasError
              ? ErrorStateWidget(type: ErrorType.network, onRetry: _load)
              : _announcements.isEmpty
                  ? const ErrorStateWidget(type: ErrorType.empty)
                  : CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: FadeInDown(
                            child: Container(
                              margin: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF1A2744), Color(0xFF0F172A)],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppTheme.gold.withAlpha(40)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.campaign_rounded, color: AppTheme.gold, size: 28),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Duyurular', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 16)),
                                        Text('${_announcements.length} adet duyuru', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (ctx, i) {
                                final a = _announcements[i];
                                return FadeInUp(
                                  delay: Duration(milliseconds: 60 * i),
                                  child: _AnnouncementCard(announcement: a),
                                );
                              },
                              childCount: _announcements.length,
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class _AnnouncementCard extends StatefulWidget {
  final Announcement announcement;
  const _AnnouncementCard({required this.announcement});

  @override
  State<_AnnouncementCard> createState() => _AnnouncementCardState();
}

class _AnnouncementCardState extends State<_AnnouncementCard> {
  bool _expanded = false;

  Color get _typeColor {
    switch (widget.announcement.type) {
      case AnnouncementType.urgent:  return AppTheme.danger;
      case AnnouncementType.warning: return AppTheme.warning;
      case AnnouncementType.event:   return const Color(0xFF8B5CF6);
      case AnnouncementType.info:    return AppTheme.gold;
    }
  }

  IconData get _typeIcon {
    switch (widget.announcement.type) {
      case AnnouncementType.urgent:  return Icons.priority_high_rounded;
      case AnnouncementType.warning: return Icons.warning_amber_rounded;
      case AnnouncementType.event:   return Icons.celebration_rounded;
      case AnnouncementType.info:    return Icons.info_outline_rounded;
    }
  }

  String get _typeLabel {
    switch (widget.announcement.type) {
      case AnnouncementType.urgent:  return 'ACİL';
      case AnnouncementType.warning: return 'UYARI';
      case AnnouncementType.event:   return 'ETKİNLİK';
      case AnnouncementType.info:    return 'BİLGİ';
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} dakika önce';
    if (diff.inHours < 24)   return '${diff.inHours} saat önce';
    if (diff.inDays < 7)     return '${diff.inDays} gün önce';
    return '${dt.day}.${dt.month}.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.announcement;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: a.isPinned ? _typeColor.withAlpha(100) : AppTheme.border,
            width: a.isPinned ? 1.5 : 1,
          ),
          boxShadow: a.isPinned
              ? [BoxShadow(color: _typeColor.withAlpha(30), blurRadius: 12, offset: const Offset(0, 4))]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _typeColor.withAlpha(25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_typeIcon, size: 12, color: _typeColor),
                            const SizedBox(width: 4),
                            Text(_typeLabel, style: TextStyle(fontSize: 10, color: _typeColor, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      if (a.isPinned) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.push_pin_rounded, size: 14, color: AppTheme.gold),
                      ],
                      const Spacer(),
                      Text(_timeAgo(a.createdAt), style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    a.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                    firstChild: Text(a.body, style: const TextStyle(color: AppTheme.textSecondary, height: 1.6, fontSize: 13)),
                    secondChild: Text(
                      a.body,
                      style: const TextStyle(color: AppTheme.textSecondary, height: 1.6, fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              height: 1,
              color: AppTheme.border.withAlpha(80),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    _expanded ? 'Kapat ▲' : 'Devamını Oku ▼',
                    style: TextStyle(fontSize: 11, color: _typeColor, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
