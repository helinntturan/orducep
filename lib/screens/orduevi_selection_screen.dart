import 'package:flutter/material.dart';
import '../services/auth.service.dart';
import '../services/data.service.dart';
import '../utils/theme.dart';
import 'login_screen.dart';
import 'main_layout_screen.dart';

class OrdueviSelectionScreen extends StatefulWidget {
  final AuthService authService;
  
  const OrdueviSelectionScreen({super.key, required this.authService});

  @override
  State<OrdueviSelectionScreen> createState() => _OrdueviSelectionScreenState();
}

class _OrdueviSelectionScreenState extends State<OrdueviSelectionScreen> {
  final DataService _dataService = DataService();
  List<dynamic> _allOrduevis = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _dataService.getAllOrduevis();
    if (mounted) {
      setState(() {
        _allOrduevis = data;
        _isLoading = false;
      });
    }
  }

  List<dynamic> get _filteredOrduevis {
    final q = _searchQuery.toLowerCase();
    return _allOrduevis.where((o) {
      final name = (o['name'] ?? '').toString().toLowerCase();
      final location = (o['location'] ?? o['address'] ?? '').toString().toLowerCase();
      return name.contains(q) || location.contains(q);
    }).toList();
  }

  void _logout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)));
  }

  void _selectOrduevi(dynamic o) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MainLayoutScreen(
        ordueviId: o['id'].toString(), 
        ordueviName: o['name'],
        authService: widget.authService,
      )
    ));
  }

  Widget _buildCard(dynamic o) {
    return GestureDetector(
      onTap: () => _selectOrduevi(o),
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                   o['imageUrl'] ?? 'assets/orduevi.png',
                   height: 180,
                   width: double.infinity,
                   fit: BoxFit.cover,
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.bgPrimary.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.star, color: AppTheme.gold, size: 14),
                        SizedBox(width: 4),
                        Text('4.9', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(o['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary)),
                      const Icon(Icons.arrow_forward_ios, color: AppTheme.gold, size: 16),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppTheme.textMuted, size: 14),
                      const SizedBox(width: 4),
                      Text(o['location'] ?? o['address'] ?? '', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('ORDUCEP', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.w900, letterSpacing: 4)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.textMuted),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Tesis ara...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.gold),
                filled: true,
                fillColor: AppTheme.bgSecondary,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: _isLoading 
            ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
            : _filteredOrduevis.isEmpty
              ? const Center(child: Text('Tesis bulunamadı.', style: TextStyle(color: AppTheme.textMuted)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _filteredOrduevis.length,
                  itemBuilder: (context, index) {
                    return _buildCard(_filteredOrduevis[index]);
                  },
                ),
          ),
        ],
      ),
    );
  }
}
