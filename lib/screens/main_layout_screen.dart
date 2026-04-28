import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth.service.dart';
import '../services/data.service.dart';
import '../utils/theme.dart';
import '../models/facility.model.dart';
import 'login_screen.dart';
import 'orduevi_selection_screen.dart';
import 'home_screen.dart';
import 'facility_screen.dart';
import 'profile_screen.dart';
import 'announcements_screen.dart';
import 'contact_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  final String ordueviId;
  final String ordueviName;
  final AuthService authService;

  const MainLayoutScreen({
    super.key,
    required this.ordueviId,
    required this.ordueviName,
    required this.authService,
  });

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> with TickerProviderStateMixin {
  final DataService _dataService = DataService();
  List<Facility> _facilities = [];
  int _currentTab = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final facilities = await _dataService.getFacilities(widget.ordueviId);
    if (mounted) {
      setState(() {
        _facilities = facilities;
        _isLoading = false;
      });
    }
  }

  void _changeOrduevi() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrdueviSelectionScreen(authService: widget.authService)),
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Çıkış Yap', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        content: const Text('Hesabınızdan çıkmak istediğinize emin misiniz?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await widget.authService.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)),
        (route) => false,
      );
    }
  }

  void _openFacility(Facility facility) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => FacilityScreen(facility: facility, authService: widget.authService),
        transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  List<Widget> get _tabs => [
    HomeScreen(
      ordueviName: widget.ordueviName,
      userName: widget.authService.loggedInUser?.firstName ?? 'Misafir',
      facilities: _facilities,
      onFacilitySelected: (facilityId) {
        final idx = _facilities.indexWhere((f) => f.id == facilityId);
        if (idx != -1) _openFacility(_facilities[idx]);
      },
    ),
    _FacilitiesTab(
      facilities: _facilities,
      isLoading: _isLoading,
      authService: widget.authService,
      onRefresh: _loadData,
      onOpen: _openFacility,
    ),
    const AnnouncementsScreen(),
    ContactScreen(
      authService: widget.authService, 
      ordueviId: widget.ordueviId, 
      ordueviName: widget.ordueviName
    ),
    ProfileScreen(authService: widget.authService),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (_currentTab != 0) {
          setState(() => _currentTab = 0);
        } else {
          HapticFeedback.mediumImpact();
          final exit = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AppTheme.bgCard,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Uygulamadan Çık', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
              content: const Text('Uygulamadan çıkmak istiyor musunuz?', style: TextStyle(color: AppTheme.textSecondary)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hayır')),
                ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Evet')),
              ],
            ),
          );
          if (exit == true && context.mounted) SystemNavigator.pop();
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: AppTheme.bgPrimary,
          appBar: _buildAppBar(),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
            child: KeyedSubtree(
              key: ValueKey<int>(_currentTab),
              child: _tabs[_currentTab],
            ),
          ),
          bottomNavigationBar: _buildBottomNav(),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final titles = [widget.ordueviName, 'Tesisler', 'Duyurular', 'İletişim', 'Profilim'];
    return AppBar(
      backgroundColor: AppTheme.bgPrimary,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: AppTheme.border, height: 1),
      ),
      title: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          titles[_currentTab],
          key: ValueKey(_currentTab),
          style: const TextStyle(
            color: AppTheme.gold,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
      actions: [
        if (_currentTab == 0)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _changeOrduevi,
              icon: const Icon(Icons.swap_horiz, size: 16, color: AppTheme.gold),
              label: const Text('Değiştir', style: TextStyle(fontSize: 12, color: AppTheme.gold)),
              style: TextButton.styleFrom(
                side: const BorderSide(color: AppTheme.gold),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        if (_currentTab == 4)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.danger),
              onPressed: _logout,
              tooltip: 'Çıkış Yap',
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav() {
    const items = [
      _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Anasayfa'),
      _NavItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Tesisler'),
      _NavItem(icon: Icons.campaign_outlined, activeIcon: Icons.campaign_rounded, label: 'Duyurular'),
      _NavItem(icon: Icons.support_agent_outlined, activeIcon: Icons.support_agent_rounded, label: 'İletişim'),
      _NavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Profilim'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = _currentTab == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _currentTab = index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? AppTheme.gold.withAlpha(25) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            isActive ? item.activeIcon : item.icon,
                            key: ValueKey(isActive),
                            color: isActive ? AppTheme.gold : AppTheme.textMuted,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                            color: isActive ? AppTheme.gold : AppTheme.textMuted,
                          ),
                          child: Text(item.label),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

// ─── Tesisler Sekmesi ─────────────────────────────────────────────────────────
class _FacilitiesTab extends StatefulWidget {
  final List<Facility> facilities;
  final bool isLoading;
  final AuthService authService;
  final Future<void> Function() onRefresh;
  final void Function(Facility) onOpen;

  const _FacilitiesTab({
    required this.facilities,
    required this.isLoading,
    required this.authService,
    required this.onRefresh,
    required this.onOpen,
  });

  @override
  State<_FacilitiesTab> createState() => _FacilitiesTabState();
}

class _FacilitiesTabState extends State<_FacilitiesTab> {
  String _selectedCategory = 'Tümü';

  static const _categories = ['Tümü', 'Kuaför', 'Lokanta', 'Spor', 'Sağlık', 'Diğer'];

  static const _typeMap = {
    'barber': 'Kuaför', 'restaurant': 'Lokanta',
    'pastry': 'Lokanta', 'cafe': 'Lokanta',
    'pool': 'Spor', 'gym': 'Spor',
    'health': 'Sağlık', 'spa': 'Sağlık',
  };

  static const _typeIcons = {
    'barber': Icons.content_cut,         'restaurant': Icons.restaurant,
    'pastry': Icons.cookie,               'cafe': Icons.coffee,
    'pool': Icons.pool,                   'gym': Icons.fitness_center,
    'health': Icons.local_hospital_outlined, 'spa': Icons.spa_outlined,
  };

  static const _typeColors = {
    'barber': Color(0xFF8B5CF6),   'restaurant': Color(0xFFF59E0B),
    'pastry': Color(0xFFD97706),   'cafe': Color(0xFFB45309),
    'pool': Color(0xFF06B6D4),     'gym': Color(0xFF10B981),
    'health': Color(0xFFEF4444),   'spa': Color(0xFFEC4899),
  };

  List<Facility> get _filtered {
    if (_selectedCategory == 'Tümü') return widget.facilities;
    return widget.facilities.where((f) => (_typeMap[f.type] ?? 'Diğer') == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppTheme.gold,
      backgroundColor: AppTheme.bgCard,
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = _categories[i];
                  final isActive = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () { HapticFeedback.selectionClick(); setState(() => _selectedCategory = cat); },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: isActive ? AppTheme.gold : AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isActive ? AppTheme.gold : AppTheme.border),
                      ),
                      child: Text(cat, style: TextStyle(color: isActive ? AppTheme.bgPrimary : AppTheme.textSecondary, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                    ),
                  );
                },
              ),
            ),
          ),
          if (widget.isLoading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: AppTheme.gold)))
          else if (_filtered.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off_rounded, size: 64, color: AppTheme.textMuted.withAlpha(100)),
                    const SizedBox(height: 16),
                    Text('$_selectedCategory kategorisinde tesis bulunamadı.', style: const TextStyle(color: AppTheme.textMuted, fontSize: 14), textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 0.95,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final f = _filtered[index];
                    return Hero(
                      tag: 'facility-${f.id}',
                      child: _FacilityCard(
                        facility: f,
                        accentColor: _typeColors[f.type] ?? AppTheme.gold,
                        icon: _typeIcons[f.type] ?? Icons.room_service_outlined,
                        onTap: () => widget.onOpen(f),
                      ),
                    );
                  },
                  childCount: _filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Tesis Kartı ──────────────────────────────────────────────────────────────
class _FacilityCard extends StatelessWidget {
  final Facility facility;
  final Color accentColor;
  final IconData icon;
  final VoidCallback onTap;

  const _FacilityCard({required this.facility, required this.accentColor, required this.icon, required this.onTap});

  bool get _isOpen {
    if (facility.openingTime == null || facility.closingTime == null) return true;
    final now = TimeOfDay.now();
    final op = facility.openingTime!.split(':');
    final cl = facility.closingTime!.split(':');
    final open = TimeOfDay(hour: int.parse(op[0]), minute: int.parse(op[1]));
    final close = TimeOfDay(hour: int.parse(cl[0]), minute: int.parse(cl[1]));
    final nowM = now.hour * 60 + now.minute;
    return nowM >= open.hour * 60 + open.minute && nowM < close.hour * 60 + close.minute;
  }

  @override
  Widget build(BuildContext context) {
    final open = _isOpen;
    return GestureDetector(
      onTap: () { HapticFeedback.lightImpact(); onTap(); },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border),
          boxShadow: [BoxShadow(color: accentColor.withAlpha(20), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(25),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Icon(icon, size: 44, color: accentColor),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(facility.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(width: 7, height: 7, decoration: BoxDecoration(color: open ? AppTheme.success : AppTheme.danger, shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Text(open ? 'Açık' : 'Kapalı', style: TextStyle(fontSize: 11, color: open ? AppTheme.success : AppTheme.danger, fontWeight: FontWeight.w600)),
                      if (facility.openingTime != null) ...[
                        const Spacer(),
                        Flexible(child: Text('${facility.openingTime}-${facility.closingTime}', style: const TextStyle(fontSize: 10, color: AppTheme.textMuted), overflow: TextOverflow.ellipsis)),
                      ],
                    ],
                  ),
                  if (facility.isAppointmentBased) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: accentColor.withAlpha(30), borderRadius: BorderRadius.circular(8)),
                      child: Text('Randevulu', style: TextStyle(fontSize: 10, color: accentColor, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
