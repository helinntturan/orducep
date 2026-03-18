import 'package:flutter/material.dart';
import '../services/auth.service.dart';
import '../services/data.service.dart';
import '../utils/theme.dart';
import 'login_screen.dart';
import 'orduevi_selection_screen.dart';
import 'home_screen.dart';
import 'facility_screen.dart';
import 'profile_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  final String ordueviId;
  final String ordueviName;
  final AuthService authService;

  const MainLayoutScreen({super.key, required this.ordueviId, required this.ordueviName, required this.authService});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  final DataService _dataService = DataService();
  List<dynamic> _facilities = [];
  String _currentView = 'home';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final facilities = await _dataService.getFacilities(widget.ordueviId);
    setState(() {
      _facilities = facilities;
      _isLoading = false;
    });
  }

  void _setMainView(String view) {
    setState(() {
      _currentView = view;
    });
  }

  void _navigateToFromDrawer(String view) {
    _setMainView(view);
    Navigator.pop(context); // Close Drawer
  }

  void _changeOrduevi() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrdueviSelectionScreen(authService: widget.authService)));
  }

  void _logout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)), (route) => false);
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.gold));
    }
    
    if (_currentView == 'home') {
      return HomeScreen(
        ordueviName: widget.ordueviName,
        facilities: _facilities,
        onFacilitySelected: _setMainView,
      );
    }
    if (_currentView == 'profile') return ProfileScreen(authService: widget.authService);
    
    // Otherwise it's a facility
    final facility = _facilities.firstWhere((f) => f['id'].toString() == _currentView, orElse: () => null);
    if (facility != null) {
      return FacilityScreen(facility: facility, authService: widget.authService);
    }

    return const Center(child: Text('Sayfa Bulunamadı'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.bgPrimary,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1.0), child: Container(color: AppTheme.border, height: 1.0)),
        elevation: 0,
        title: Text(widget.ordueviName, style: const TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        actions: [
          TextButton(
            onPressed: _changeOrduevi,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: Size.zero,
              side: const BorderSide(color: AppTheme.gold),
            ),
            child: const Text('Tesis Değiştir', style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 12),
          if (widget.authService.loggedInUser != null)
            GestureDetector(
              onTap: () {
                setState(() => _currentView = 'profile');
              },
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppTheme.borderStrong,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  '👤 ${widget.authService.loggedInUser!.firstName} ${widget.authService.loggedInUser!.lastName}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppTheme.bgCard,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              decoration: const BoxDecoration(
                color: AppTheme.bgInput,
                border: Border(bottom: BorderSide(color: AppTheme.border)),
              ),
              child: Row(
                children: const [
                  Text('HİZMETLER', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 2)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                   _buildDrawerItem('🏠 Ana Sayfa', 'home', _currentView == 'home'),
                   ..._facilities.map((f) => _buildDrawerItem('• ${f['name']}', f['id'].toString(), _currentView == f['id'].toString())),
                ],
              ),
            ),
            const Divider(color: AppTheme.border),
            _buildDrawerItem('👤 Profilim', 'profile', _currentView == 'profile'),
            ListTile(
              title: const Text('↩ Tesis Değiştir', style: TextStyle(color: AppTheme.warning, fontWeight: FontWeight.w500)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: _changeOrduevi,
            ),
            ListTile(
              title: const Text('Çıkış Yap', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w500)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: _logout,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildDrawerItem(String title, String viewId, bool isActive) {
    return ListTile(
      title: Text(
        title, 
        style: TextStyle(
          color: isActive ? AppTheme.gold : AppTheme.textSecondary,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          fontSize: 14.7,
        )
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      tileColor: isActive ? AppTheme.borderStrong : Colors.transparent,
      onTap: () => _navigateToFromDrawer(viewId),
    );
  }
}
