import 'package:flutter/material.dart';
import '../services/auth.service.dart';
import '../services/data.service.dart';
import '../utils/theme.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  final AuthService authService;

  const AdminScreen({super.key, required this.authService});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final DataService _dataService = DataService();
  
  // Navigation State
  String? _editingOrdueviId;
  Map<String, dynamic>? _editingFacility;
  
  // Search and Lists
  String _adminSearchQuery = '';
  List<dynamic> _allOrduevis = [];
  List<dynamic> _currentFacilities = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOrduevis();
  }

  Future<void> _loadOrduevis() async {
    setState(() => _isLoading = true);
    final data = await _dataService.getAllOrduevis();
    setState(() {
      _allOrduevis = data;
      _isLoading = false;
    });
  }

  Future<void> _openManage(String ordueviId) async {
    setState(() => _isLoading = true);
    final facilities = await _dataService.getFacilities(ordueviId);
    setState(() {
      _editingOrdueviId = ordueviId;
      _currentFacilities = facilities;
      _isLoading = false;
    });
  }

  List<dynamic> get _filteredAdminOrduevis {
    final q = _adminSearchQuery.toLowerCase();
    return _allOrduevis.where((o) {
      final name = (o['name'] ?? '').toString().toLowerCase();
      final location = (o['location'] ?? o['address'] ?? '').toString().toLowerCase();
      return name.contains(q) || location.contains(q);
    }).toList();
  }

  void _logout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: _isLoading 
                    ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: _editingOrdueviId == null ? _buildMainAdminView() : _buildFacilityManageView(),
                      ),
                ),
              ],
            ),
            if (_editingFacility != null) _buildEditModal(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    bool isManaging = _editingOrdueviId != null;
    final currentOrduevi = isManaging ? _allOrduevis.firstWhere((o) => o['id'] == _editingOrdueviId) : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF060A13).withOpacity(0.8),
        border: const Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.business, color: AppTheme.gold, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isManaging ? 'Tesis Yönetimi' : 'Admin Panel', style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                Text(isManaging ? currentOrduevi['name'] : 'Süper Yönetici', style: const TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          if (isManaging)
            OutlinedButton(
              onPressed: () => setState(() => _editingOrdueviId = null),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textPrimary,
                side: const BorderSide(color: AppTheme.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: const Text('← Geri Dön', style: TextStyle(fontSize: 12)),
            )
          else
            IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.danger, size: 24),
              onPressed: _logout,
            ),
        ],
      ),
    );
  }

  Widget _buildMainAdminView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search
        TextField(
          onChanged: (v) => setState(() => _adminSearchQuery = v),
          decoration: InputDecoration(
            hintText: '🔍 Orduevi ara...',
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            filled: true,
            fillColor: AppTheme.bgInput,
          ),
        ),
        const SizedBox(height: 24),
        // Add Orduevi Card
        _buildCard(
          title: 'Yeni Orduevi Ekle',
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(flex: 2, child: TextField(decoration: InputDecoration(labelText: 'Tesis Adı', hintText: 'Örn: Sivas Orduevi'))),
                  const SizedBox(width: 8),
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Konum', hintText: 'Merkez / Sivas'))),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showBackendSnack(),
                  child: const Text('EKLE'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Orduevi List
        Text('Kayıtlı Tesisler (${_filteredAdminOrduevis.length})', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 16),
        ..._filteredAdminOrduevis.map((o) => _buildListItem(
          title: o['name'],
          subtitle: o['location'] ?? o['address'] ?? '',
          actionLabel: 'Yönet',
          onAction: () => _openManage(o['id'].toString()),
          onDelete: () => _showBackendSnack(),
        )),
      ],
    );
  }

  Widget _buildFacilityManageView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCard(
          title: 'Yeni Hizmet Birimi Ekle',
          child: Column(
            children: [
              const TextField(decoration: InputDecoration(labelText: 'Birim Adı', hintText: 'Örn: Erkek Kuaförü')),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      value: 'true',
                      dropdownColor: AppTheme.bgCard,
                      items: const [
                        DropdownMenuItem(value: 'true', child: Text('Randevulu', style: TextStyle(fontSize: 12))),
                        DropdownMenuItem(value: 'false', child: Text('Randevusuz', style: TextStyle(fontSize: 12))),
                      ],
                      onChanged: (v) {},
                      decoration: const InputDecoration(labelText: 'Tip'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Açılış', hintText: '08:00'))),
                  const SizedBox(width: 8),
                  const Expanded(child: TextField(decoration: InputDecoration(labelText: 'Kapanış', hintText: '17:00'))),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showBackendSnack(),
                  child: const Text('EKLE'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Mevcut Hizmet Birimleri (${_currentFacilities.length})', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 16),
        ..._currentFacilities.asMap().entries.map((entry) => _buildListItem(
          title: '${entry.key + 1}. ${entry.value['name']}',
          subtitle: '${entry.value['hours']?['weekdayOpen'] ?? '08:00'} - ${entry.value['hours']?['weekdayClose'] ?? '17:00'} · ${entry.value['isAppointmentBased'] ? 'Randevulu' : 'Randevusuz'}',
          actionLabel: 'Düzenle',
          onAction: () => setState(() => _editingFacility = Map<String, dynamic>.from(entry.value)),
          isFacility: true,
        )),
      ],
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppTheme.gold, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildListItem({required String title, required String subtitle, required String actionLabel, required VoidCallback onAction, VoidCallback? onDelete, bool isFacility = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isFacility ? AppTheme.bgInput : AppTheme.bgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Row(
            children: [
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFacility ? Colors.transparent : AppTheme.gold,
                  foregroundColor: isFacility ? AppTheme.gold : const Color(0xFF060A13),
                  side: isFacility ? const BorderSide(color: AppTheme.gold) : null,
                  elevation: isFacility ? 0 : 2,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: Text(actionLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              if (onDelete != null) 
                IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.danger, size: 20), onPressed: onDelete),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditModal() {
    final facility = _editingFacility!;
    return Container(
      color: Colors.black87,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            children: [
              // Modal Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(facility['name'], style: const TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text('Tesisin kurallarını ve fiyatlandırmasını yapılandırın.', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                        ],
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.close, color: AppTheme.textPrimary), onPressed: () => setState(() => _editingFacility = null)),
                  ],
                ),
              ),
              const Divider(color: AppTheme.border),
              // Modal Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Vitrin & Açıklama', style: TextStyle(color: AppTheme.gold, fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      TextField(maxLines: 3, decoration: InputDecoration(hintText: facility['desc'] ?? 'Açıklama...')),
                      const SizedBox(height: 24),
                      const Text('Mesai Saatleri', style: TextStyle(color: AppTheme.gold, fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: const [
                          Expanded(child: TextField(decoration: InputDecoration(labelText: 'Açılış', hintText: '08:00'))),
                          SizedBox(width: 8),
                          Expanded(child: TextField(decoration: InputDecoration(labelText: 'Kapanış', hintText: '17:00'))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Modal Footer
              const Divider(color: AppTheme.border),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => setState(() => _editingFacility = null), child: const Text('İptal', style: TextStyle(color: AppTheme.textMuted))),
                    const SizedBox(width: 12),
                    ElevatedButton(onPressed: () => _showBackendSnack(), child: const Text('KAYDET')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBackendSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bu özellik backend entegrasyonu sonrasında aktif olacaktır.'), backgroundColor: AppTheme.gold),
    );
  }
}
