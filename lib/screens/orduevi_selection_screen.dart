import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:geolocator/geolocator.dart';
import '../services/auth.service.dart';
import '../services/data.service.dart';
import '../utils/theme.dart';
import '../models/orduevi.model.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/review_widgets.dart';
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
  final ScrollController _scrollController = ScrollController();
  List<Orduevi> _allOrduevis = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _searchQuery = '';
  String _sortBy = 'puan'; 
  Position? _userPosition;

  final List<Map<String, String>> _sortOptions = [
    {'label': '⭐ Puan', 'value': 'puan'},
    {'label': '📍 Mesafe', 'value': 'mesafe'},
    {'label': '🔤 Alfabetik', 'value': 'ad'},
    {'label': '💬 Yorum', 'value': 'yorumlar'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _hasError = false; });
    try {
      _userPosition = await _determinePosition();
      final data = await _dataService.getAllOrduevis();
      
      for (var o in data) {
        if (_userPosition != null) {
          o.distance = _calculateDistance(
            _userPosition!.latitude, 
            _userPosition!.longitude, 
            o.lat, 
            o.lng
          );
        }
      }

      if (mounted) setState(() { _allOrduevis = data; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _hasError = true; _isLoading = false; });
    }
  }

  Future<Position?> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null; 

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var c = math.cos;
    var a = 0.5 - c((lat2 - lat1) * p) / 2 + 
          c(lat1 * p) * c(lat2 * p) * 
          (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * math.asin(math.sqrt(a));
  }

  List<Orduevi> get _filteredAndSortedOrduevis {
    List<Orduevi> filtered = _allOrduevis.where((o) {
      final name = o.name.toLowerCase();
      final location = o.location.toLowerCase();
      final q = _searchQuery.toLowerCase();
      return name.contains(q) || location.contains(q);
    }).toList();

    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'puan': return b.rating.compareTo(a.rating);
        case 'mesafe': return (a.distance ?? 99999).compareTo(b.distance ?? 99999);
        case 'ad': return a.name.compareTo(b.name);
        case 'yorumlar': return b.reviewCount.compareTo(a.reviewCount);
        default: return 0;
      }
    });
    return filtered;
  }

  void _showReviews(Orduevi o) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReviewListSheet(ordueviName: o.name, authService: widget.authService),
    );
  }

  void _logout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)));
  }

  Widget _buildSortBar() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _sortOptions.length,
        itemBuilder: (context, index) {
          final opt = _sortOptions[index];
          final isSelected = _sortBy == opt['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(opt['label']!),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  setState(() => _sortBy = opt['value']!);
                  // Listenin başına dön
                  if (_scrollController.hasClients) {
                    _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                  }
                }
              },
              backgroundColor: AppTheme.bgSecondary,
              selectedColor: AppTheme.gold,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.bgPrimary : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              side: BorderSide(color: isSelected ? AppTheme.gold : AppTheme.border, width: 1),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(Orduevi o, int index) {
    return FadeInUp(
      delay: Duration(milliseconds: 100 * index),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MainLayoutScreen(ordueviId: o.id, ordueviName: o.name, authService: widget.authService))),
        child: Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.border),
            boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 10, offset: const Offset(0, 5))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                   Image.asset(o.imageUrl ?? 'assets/orduevi.png', height: 200, width: double.infinity, fit: BoxFit.cover),
                   Positioned(
                    top: 16, right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                      child: Row(children: [
                        const Icon(Icons.star, color: AppTheme.gold, size: 16),
                        const SizedBox(width: 4),
                        Text(o.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ]),
                    ),
                   ),
                   if (o.distance != null)
                   Positioned(
                    top: 16, left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.blueAccent.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(20)),
                      child: Text('${o.distance!.toStringAsFixed(1)} km', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                   ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          const Icon(Icons.location_on, color: AppTheme.gold, size: 16),
                          const SizedBox(width: 4),
                          Text(o.location, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        ]),
                        GestureDetector(
                          onTap: () => _showReviews(o),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: AppTheme.bgSecondary, borderRadius: BorderRadius.circular(10)),
                            child: Text('${o.reviewCount} yorum', style: const TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ),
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
          IconButton(icon: const Icon(Icons.logout, color: AppTheme.textMuted), onPressed: _logout),
        ],
      ),
      body: Column(
        children: [
          FadeInDown(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Tesis ara...',
                  hintStyle: const TextStyle(color: AppTheme.textMuted),
                  prefixIcon: const Icon(Icons.search, color: AppTheme.gold),
                  filled: true,
                  fillColor: AppTheme.bgCard,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
            ),
          ),
          FadeIn(delay: const Duration(milliseconds: 200), child: _buildSortBar()),
          Expanded(
            child: _isLoading
            ? ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 24), itemCount: 3, itemBuilder: (_, _) => const OrdueviCardShimmer())
            : _hasError
              ? ErrorStateWidget(type: ErrorType.network, onRetry: _loadData)
              : RefreshIndicator(
                  color: AppTheme.gold,
                  onRefresh: _loadData,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    itemCount: _filteredAndSortedOrduevis.length,
                    itemBuilder: (context, index) => _buildCard(_filteredAndSortedOrduevis[index], index),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
