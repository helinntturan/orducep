import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../services/auth.service.dart';
import '../services/data.service.dart';
import '../utils/theme.dart';
import '../models/orduevi.model.dart';
import '../widgets/error_state_widget.dart';
import 'login_screen.dart';
import 'main_layout_screen.dart';
import '../widgets/shimmer_loading.dart';

class OrdueviSelectionScreen extends StatefulWidget {
  final AuthService authService;
  
  const OrdueviSelectionScreen({super.key, required this.authService});

  @override
  State<OrdueviSelectionScreen> createState() => _OrdueviSelectionScreenState();
}

class _OrdueviSelectionScreenState extends State<OrdueviSelectionScreen> {
  final DataService _dataService = DataService();
  List<Orduevi> _allOrduevis = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _hasError = false; });
    try {
      final data = await _dataService.getAllOrduevis();
      if (mounted) setState(() { _allOrduevis = data; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _hasError = true; _isLoading = false; });
    }
  }

  List<Orduevi> get _filteredOrduevis {
    final q = _searchQuery.toLowerCase();
    return _allOrduevis.where((o) {
      final name = o.name.toLowerCase();
      final location = o.location.toLowerCase();
      return name.contains(q) || location.contains(q);
    }).toList();
  }

  void _logout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)));
  }

  void _selectOrduevi(Orduevi o) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MainLayoutScreen(
        ordueviId: o.id, 
        ordueviName: o.name,
        authService: widget.authService,
      )
    ));
  }

  Widget _buildCard(Orduevi o, int index) {
    return FadeInUp(
      delay: Duration(milliseconds: 100 * index),
      child: GestureDetector(
        onTap: () => _selectOrduevi(o),
        child: Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(77),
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
                     o.imageUrl ?? 'assets/orduevi.png',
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
                        color: AppTheme.bgPrimary.withAlpha(204),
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
                        Text(o.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary)),
                        const Icon(Icons.arrow_forward_ios, color: AppTheme.gold, size: 16),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppTheme.textMuted, size: 14),
                        const SizedBox(width: 4),
                        Text(o.location, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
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
          FadeInDown(
            child: Padding(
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
          ),
          Expanded(
            child: _isLoading
            ? ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: 3,
                itemBuilder: (context, index) => const OrdueviCardShimmer(),
              )
            : _hasError
              ? ErrorStateWidget(type: ErrorType.network, onRetry: _loadData)
              : _filteredOrduevis.isEmpty
                ? ErrorStateWidget(
                    type: _searchQuery.isEmpty ? ErrorType.empty : ErrorType.notFound,
                    message: _searchQuery.isEmpty ? 'Henüz orduevi eklenmemiş.' : '"$_searchQuery" için sonuç bulunamadı.',
                    onRetry: _searchQuery.isEmpty ? _loadData : null,
                  )
                : RefreshIndicator(
                    color: AppTheme.gold,
                    backgroundColor: AppTheme.bgCard,
                    onRefresh: _loadData,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _filteredOrduevis.length,
                      itemBuilder: (context, index) {
                        return _buildCard(_filteredOrduevis[index], index);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
