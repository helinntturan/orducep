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
  // Kategoriler artık sabit — API'den template çekilmiyor
  final List<Map<String, String>> _categories = [
    {'label': 'Berber / Kuaför', 'category': 'TimeBased', 'appointmentMode': 'AppointmentOnly'},
    {'label': 'Lokanta / Restaurant', 'category': 'CapacityBased', 'appointmentMode': 'WalkInOnly'},
    {'label': 'Pide / Pastane', 'category': 'CapacityBased', 'appointmentMode': 'Mixed'},
    {'label': 'Spor Salonu', 'category': 'TimeBased', 'appointmentMode': 'AppointmentOnly'},
    {'label': 'Çay Bahçesi', 'category': 'SpaceBased', 'appointmentMode': 'WalkInOnly'},
    {'label': 'Diğer', 'category': 'TimeBased', 'appointmentMode': 'AppointmentOnly'},
  ];
  bool _isLoading = false;

  // Controllers for Add Orduevi
  final TextEditingController _newOrdueviNameController = TextEditingController();
  final TextEditingController _newOrdueviAddressController = TextEditingController();

  // Controllers for Add Facility
  final TextEditingController _newFacilityNameController = TextEditingController();
  final TextEditingController _newFacilityOpenController = TextEditingController(text: '08:00');
  final TextEditingController _newFacilityCloseController = TextEditingController(text: '17:00');
  int _selectedCategoryIndex = 0;

  // Controllers for Edit Facility
  final TextEditingController _editFacilityDescController = TextEditingController();
  final TextEditingController _editFacilityOpenController = TextEditingController();
  final TextEditingController _editFacilityCloseController = TextEditingController();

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

  Future<void> _createOrduevi() async {
    if (_newOrdueviNameController.text.isEmpty || _newOrdueviAddressController.text.isEmpty) return;
    setState(() => _isLoading = true);
    final success = await _dataService.createOrduevi({
      'name': _newOrdueviNameController.text,
      'location': _newOrdueviAddressController.text,
    });
    if (success) {
      _newOrdueviNameController.clear();
      _newOrdueviAddressController.clear();
      await _loadOrduevis();
    } else {
      setState(() => _isLoading = false);
      _showError('Orduevi eklenemedi.');
    }
  }

  Future<void> _deleteOrduevi(String id) async {
    setState(() => _isLoading = true);
    final success = await _dataService.deleteOrduevi(id);
    if (success) {
      await _loadOrduevis();
    } else {
      setState(() => _isLoading = false);
      _showError('Orduevi silinemedi.');
    }
  }

  Future<void> _createFacility() async {
    if (_editingOrdueviId == null || _newFacilityNameController.text.isEmpty) return;
    setState(() => _isLoading = true);
    final cat = _categories[_selectedCategoryIndex];
    final success = await _dataService.createFacility({
      'ordueviId': _editingOrdueviId!,
      'name': _newFacilityNameController.text,
      'category': cat['category']!,
      'appointmentMode': cat['appointmentMode']!,
      'openingTime': _newFacilityOpenController.text,
      'closingTime': _newFacilityCloseController.text,
    });
    if (success) {
      _newFacilityNameController.clear();
      await _openManage(_editingOrdueviId!);
    } else {
      setState(() => _isLoading = false);
      _showError('Hizmet birimi eklenemedi.');
    }
  }

  Future<void> _updateFacility() async {
    if (_editingFacility == null) return;
    setState(() => _isLoading = true);
    final success = await _dataService.updateFacility(_editingFacility!['id'].toString(), {
      'description': _editFacilityDescController.text,
      'openingTime': _editFacilityOpenController.text,
      'closingTime': _editFacilityCloseController.text,
    });
    if (success) {
      _editingFacility = null;
      await _openManage(_editingOrdueviId!);
    } else {
      setState(() => _isLoading = false);
      _showError('Guncelleme basarisiz.');
    }
  }

  Future<void> _deleteFacility(String id) async {
    setState(() => _isLoading = true);
    final success = await _dataService.deleteFacility(id);
    if (success) {
      await _openManage(_editingOrdueviId!);
    } else {
      setState(() => _isLoading = false);
      _showError('Silme islemi basarisiz.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppTheme.danger));
  }

  List<dynamic> get _filteredAdminOrduevis {
    final q = _adminSearchQuery.toLowerCase();
    return _allOrduevis.where((o) {
      final name = (o.name).toLowerCase();
      final location = (o.location).toLowerCase();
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
    final currentOrduevi = isManaging ? _allOrduevis.firstWhere((o) => o.id == _editingOrdueviId) : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF060A13).withAlpha(204),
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
                Text(isManaging ? currentOrduevi!.name : 'Süper Yönetici', style: const TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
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
                  Expanded(flex: 2, child: TextField(controller: _newOrdueviNameController, decoration: const InputDecoration(labelText: 'Tesis Adı', hintText: 'Örn: Sivas Orduevi'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: _newOrdueviAddressController, decoration: const InputDecoration(labelText: 'Konum', hintText: 'Merkez / Sivas'))),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createOrduevi,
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
          title: o.name,
          subtitle: o.location,
          actionLabel: 'Yönet',
          onAction: () => _openManage(o.id.toString()),
          onDelete: () => _deleteOrduevi(o.id.toString()),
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
              TextField(controller: _newFacilityNameController, decoration: const InputDecoration(labelText: 'Birim Adı', hintText: 'Örn: Erkek Kuaförü')),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _selectedCategoryIndex,
                dropdownColor: AppTheme.bgCard,
                items: _categories.asMap().entries.map((e) => DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value['label']!, style: const TextStyle(fontSize: 12)),
                )).toList(),
                onChanged: (v) => setState(() => _selectedCategoryIndex = v ?? 0),
                decoration: const InputDecoration(labelText: 'Kategori Seçin'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(controller: _newFacilityOpenController, decoration: const InputDecoration(labelText: 'Açılış', hintText: '08:00'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: _newFacilityCloseController, decoration: const InputDecoration(labelText: 'Kapanış', hintText: '17:00'))),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createFacility,
                  child: const Text('EKLE'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Mevcut Hizmet Birimleri (${_currentFacilities.length})', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 16),
        ..._currentFacilities.asMap().entries.map((entry) {
          final f = entry.value;
          return _buildListItem(
            title: '${entry.key + 1}. ${f.name}',
            subtitle: '${f.openingTime ?? '08:00'} - ${f.closingTime ?? '17:00'} · ${f.isAppointmentBased ? 'Randevulu' : 'Randevusuz'}',
            actionLabel: 'Düzenle',
            onAction: () {
              setState(() {
                _editingFacility = {
                  'id': f.id,
                  'name': f.name,
                  'desc': f.description,
                  'openingTime': f.openingTime,
                  'closingTime': f.closingTime,
                };
                _editFacilityDescController.text = f.description ?? '';
                _editFacilityOpenController.text = f.openingTime ?? '08:00';
                _editFacilityCloseController.text = f.closingTime ?? '17:00';
              });
            },
            onDelete: () => _deleteFacility(f.id.toString()),
            isFacility: true,
          );
        }),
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
                      TextField(controller: _editFacilityDescController, maxLines: 3, decoration: const InputDecoration(hintText: 'Açıklama...')),
                      const SizedBox(height: 24),
                      const Text('Mesai Saatleri', style: TextStyle(color: AppTheme.gold, fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: _editFacilityOpenController, decoration: const InputDecoration(labelText: 'Açılış', hintText: '08:00'))),
                          const SizedBox(width: 8),
                          Expanded(child: TextField(controller: _editFacilityCloseController, decoration: const InputDecoration(labelText: 'Kapanış', hintText: '17:00'))),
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
                    ElevatedButton(onPressed: _updateFacility, child: const Text('KAYDET')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
