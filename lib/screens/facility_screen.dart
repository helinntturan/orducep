import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth.service.dart';
import '../services/reservation.service.dart';
import '../services/data.service.dart';
import '../utils/theme.dart';
import '../widgets/restaurant_booking_widget.dart';
import '../models/facility.model.dart';

class FacilityScreen extends StatefulWidget {
  final Facility facility;
  final AuthService authService;

  const FacilityScreen({super.key, required this.facility, required this.authService});

  @override
  State<FacilityScreen> createState() => _FacilityScreenState();
}

class _FacilityScreenState extends State<FacilityScreen> {
  final ReservationService _reservationService = ReservationService();
  final DataService _dataService = DataService();
  List<dynamic> _slots = [];
  List<dynamic> _apiServices = [];
  bool _loading = false;
  bool _actionLoading = false;
  Map<String, dynamic>? _selectedBookingData;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchServices();
    if (widget.facility.isAppointmentBased == true && widget.facility.type != 'restaurant') {
      _fetchSlots();
    }
  }

  Future<void> _fetchServices() async {
    final services = await _dataService.getFacilityServices(widget.facility.id);
    if (mounted) setState(() => _apiServices = services);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppTheme.gold,
            onPrimary: AppTheme.bgPrimary,
            surface: AppTheme.bgCard,
            onSurface: AppTheme.textPrimary,
          ),
          dialogTheme: const DialogTheme(backgroundColor: AppTheme.bgCard),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _fetchSlots();
    }
  }

  Future<void> _fetchSlots() async {
    setState(() => _loading = true);
    final slots = await _reservationService.getSlots(widget.facility.id, _selectedDate);
    if (mounted) {
      setState(() {
        _slots = slots;
        _loading = false;
      });
    }
  }

  Future<void> _handleRestaurantBooking() async {
    if (_selectedBookingData == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen bir masa seçiniz.'), backgroundColor: AppTheme.danger));
      return;
    }

    setState(() => _actionLoading = true);
    // In a real app we'd call API to book table. Mocking success for parity.
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _actionLoading = false);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('İşlem Başarılı', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
        content: Text(
          'Tesis: ${widget.facility.name}\nMasa: ${_selectedBookingData!['tableId']}\nKişi: ${_selectedBookingData!['guests']}\nRezervasyonunuz oluşturuldu.',
          style: const TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tamam')),
        ],
      ),
    );
  }

  Future<void> _handleSlotClick(Map<String, dynamic> slot) async {
    final userId = widget.authService.loggedInUser?.id;
    if (userId == null) return;

    if (slot['isAvailable'] == true) {
      HapticFeedback.lightImpact();
      setState(() => _actionLoading = true);

      final success = await _reservationService.confirmReservation({
        'facilityId': widget.facility.id,
        'facilityName': widget.facility.name,
        'ordueviName': 'Ordu Orduevi', // Varsayılan veya seçili orduevi adı
        'startTime': slot['startTime'],
        'userId': userId,
        'slotId': slot['id'],
      });

      if (!mounted) return;
      
      if (success) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Randevunuz Başarıyla Oluşturuldu!'), backgroundColor: AppTheme.success));
         await _fetchSlots();
      } else {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rezervasyon başarısız oldu. Lütfen tekrar deneyin.'), backgroundColor: AppTheme.danger));
      }
      setState(() => _actionLoading = false);
    } else {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Üzgünüz, bu saat dilimi doludur.'), backgroundColor: AppTheme.danger));
    }
  }

  Widget _buildTopBanner() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.facility.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.gold)),
            const SizedBox(height: 12),
            Text(
              widget.facility.description ?? 'Tesisimiz en iyi hizmeti vermek için belirli saatler aralığında hizmet sağlamaktadır.',
              style: const TextStyle(color: AppTheme.textSecondary, height: 1.6, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkingHoursCard() {
    final open = widget.facility.openingTime?.substring(0, 5) ?? '08:00';
    final close = widget.facility.closingTime?.substring(0, 5) ?? '17:00';
    final isBarber = widget.facility.type == 'barber';
    final icon = isBarber ? Icons.content_cut : Icons.schedule;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.gold, size: 18),
              const SizedBox(width: 8),
              const Text('Çalışma Saatleri', style: TextStyle(color: AppTheme.gold, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 14),
          _buildHoursRow('Hafta İçi', '$open – $close'),
          const SizedBox(height: 8),
          _buildHoursRow('Hafta Sonu', '$open – $close'),
        ],
      ),
    );
  }

  Widget _buildHoursRow(String label, String hours) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.bgPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border),
          ),
          child: Text(hours, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildServicesCard() {
    // Önce API'den gelen servisleri kullan, yoksa modeldekiler
    final List<dynamic> rawServices = _apiServices.isNotEmpty ? _apiServices : (widget.facility.services ?? []);

    // Kategoriye göre grupla
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var s in rawServices) {
      final name = (s is Map ? s['serviceName'] ?? s['name'] ?? '' : (s as FacilityService).name).toString();
      final price = (s is Map ? (s['price'] as num?)?.toDouble() ?? 0.0 : (s as FacilityService).price);
      final cat = (s is Map ? s['category'] ?? 'HİZMETLER' : (s as FacilityService).category ?? 'HİZMETLER').toString().toUpperCase();
      final dur = s is Map ? s['durationMinutes'] : null;
      if (!grouped.containsKey(cat)) grouped[cat] = [];
      grouped[cat]!.add({'name': name, 'price': price, 'duration': dur});
    }

    final bool isBarber = widget.facility.type == 'barber';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isBarber ? Icons.content_cut : Icons.restaurant_menu, color: AppTheme.gold, size: 18),
              const SizedBox(width: 8),
              Text(
                isBarber ? 'Fiyat Listesi' : 'Hizmet & Menü',
                style: const TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border),
          if (rawServices.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.price_check, color: AppTheme.textMuted, size: 36),
                    SizedBox(height: 8),
                    Text('Fiyat listesi yükleniyor...', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  ],
                ),
              ),
            )
          else
            ...grouped.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  // Kategori başlığı
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppTheme.gold.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      '■  ${entry.key}',
                      style: const TextStyle(color: AppTheme.gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...entry.value.map((s) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s['name'], style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 13)),
                              if (s['duration'] != null)
                                Text('${s['duration']} dk', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D1F0D),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${(s['price'] as double).toStringAsFixed(0)} ₺',
                            style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  )),
                  const Divider(color: AppTheme.border, thickness: 0.5),
                ],
              );
            }),
        ],
      ),
    );
  }

  Widget _buildWeeklyMenuCard() {
    final weeklyMenu = widget.facility.weeklyMenu;
    if (weeklyMenu == null || weeklyMenu.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_view_week, color: AppTheme.gold, size: 20),
              SizedBox(width: 10),
              Text('Haftalık Yemek Menüsü', style: TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border),
          const SizedBox(height: 8),
          ...weeklyMenu.entries.map((entry) {
            return ExpansionTile(
              title: Text(entry.key, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
              iconColor: AppTheme.gold,
              collapsedIconColor: AppTheme.textSecondary,
              childrenPadding: const EdgeInsets.only(left: 16, bottom: 12, right: 16),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: entry.value.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.fiber_manual_record, size: 8, color: AppTheme.gold),
                        const SizedBox(width: 8),
                        Expanded(child: Text(item, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                      ],
                    ),
                  )).toList(),
                )
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStandardSlotCard(Map<String, dynamic> slot) {
    final userId = widget.authService.loggedInUser?.id;
    bool isAvailable = slot['isAvailable'] == true;
    bool isMine = slot['occupiedByUserId'] == userId;
    
    Color statusColor = isAvailable ? AppTheme.success : (isMine ? AppTheme.warning : AppTheme.danger);
    String status = isAvailable ? 'MÜSAİT' : (isMine ? 'SİZİN' : 'DOLU');

    return GestureDetector(
      onTap: () {
        if (!_actionLoading) _handleSlotClick(slot);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isAvailable ? const Color(0xFF0A101E) : const Color(0xFF161625),
          border: Border.all(
            color: isAvailable ? Colors.white.withValues(alpha: 0.05) : Colors.red.withValues(alpha: 0.2),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _reservationService.formatTime(slot['startTime']), 
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 11, 
                color: isAvailable ? AppTheme.textPrimary : AppTheme.textMuted
              )
            ),
            const SizedBox(height: 2),
            Text(
              status, 
              style: TextStyle(
                fontSize: 7, 
                fontWeight: FontWeight.w900, 
                color: statusColor, 
                letterSpacing: 0.2
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard() {
    bool isRestaurant = widget.facility.type == 'restaurant';
    final months = ['Oca','Şub','Mar','Nis','May','Haz','Tem','Ağu','Eyl','Eki','Kas','Ara'];
    final days = ['Pzt','Sal','Çar','Per','Cum','Cmt','Paz'];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.facility.isAppointmentBased ? 'Randevu Saatleri' : 'Hizmet Bilgisi', 
            style: const TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)
          ),
          if (widget.facility.isAppointmentBased && !isRestaurant) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.bgPrimary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.gold.withAlpha(100)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: AppTheme.gold, size: 16),
                        const SizedBox(width: 10),
                        Text(
                          '${days[_selectedDate.weekday - 1]}, ${_selectedDate.day} ${months[_selectedDate.month - 1]} ${_selectedDate.year}',
                          style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Icon(Icons.arrow_drop_down, color: AppTheme.gold),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (!widget.facility.isAppointmentBased)
             const Padding(
               padding: EdgeInsets.symmetric(vertical: 16.0),
               child: Text('Bu tesis geliş sırasına göre hizmet vermektedir.', style: TextStyle(color: AppTheme.textSecondary, height: 1.5)),
             )
          else if (isRestaurant)
             Column(
               children: [
                 RestaurantBookingWidget(
                    facilityName: widget.facility.name,
                    onSelected: (data) => setState(() => _selectedBookingData = data),
                 ),
                 const SizedBox(height: 32),
                 SizedBox(
                   width: double.infinity,
                   child: ElevatedButton(
                     onPressed: _handleRestaurantBooking,
                     style: ElevatedButton.styleFrom(
                       minimumSize: const Size(double.infinity, 54),
                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                     ),
                     child: const Text('REZERVASYONU KESİNLEŞTİR'),
                   ),
                 ),
               ],
             )
          else if (_loading)
             const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator(color: AppTheme.gold)))
          else if (_slots.isEmpty)
             const Padding(
               padding: EdgeInsets.symmetric(vertical: 24),
               child: Center(
                 child: Column(
                   children: [
                     Icon(Icons.event_busy, color: AppTheme.textMuted, size: 48),
                     SizedBox(height: 12),
                     Text('Bu gün için uygun slot bulunamadı.', style: TextStyle(color: AppTheme.textMuted)),
                     SizedBox(height: 4),
                     Text('Başka bir tarih seçmeyi deneyin.', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                   ],
                 ),
               ),
             )
          else
             GridView.builder(
               shrinkWrap: true,
               physics: const NeverScrollableScrollPhysics(),
               itemCount: _slots.length,
               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                 crossAxisCount: 6,
                 childAspectRatio: 1.0,
                 crossAxisSpacing: 6,
                 mainAxisSpacing: 6,
               ),
               itemBuilder: (context, index) => _buildStandardSlotCard(_slots[index]),
             ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.bgPrimary,
        body: Stack(
          children: [
          RefreshIndicator(
            color: AppTheme.gold,
            backgroundColor: AppTheme.bgCard,
            onRefresh: _fetchSlots,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopBanner(),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 900) {
                       return Row(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Expanded(flex: 1, child: Column(
                             children: [
                               if (widget.facility.type == 'barber') ...[_buildWorkingHoursCard(), const SizedBox(height: 16)],
                               _buildServicesCard(),
                               if (widget.facility.type == 'restaurant') _buildWeeklyMenuCard(),
                             ],
                           )),
                           const SizedBox(width: 24),
                           Expanded(flex: 2, child: _buildBookingCard()),
                         ],
                       );
                    }
                    return Column(
                      children: [
                        _buildServicesCard(),
                        if (widget.facility.type == 'restaurant') _buildWeeklyMenuCard(),
                        const SizedBox(height: 24),
                        _buildBookingCard(),
                      ],
                    );
                  }
                ),
              ],
              ),
            ),
          ),
          if (_actionLoading)
            Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator(color: AppTheme.gold))),
        ],
      ),
    ));
  }
}

