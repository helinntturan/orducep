import 'package:flutter/material.dart';
import '../services/auth.service.dart';
import '../services/reservation.service.dart';
import '../utils/theme.dart';
import '../widgets/restaurant_booking_widget.dart';

class FacilityScreen extends StatefulWidget {
  final Map<String, dynamic> facility;
  final AuthService authService;

  const FacilityScreen({super.key, required this.facility, required this.authService});

  @override
  State<FacilityScreen> createState() => _FacilityScreenState();
}

class _FacilityScreenState extends State<FacilityScreen> {
  final ReservationService _reservationService = ReservationService();
  List<dynamic> _slots = [];
  bool _loading = false;
  bool _actionLoading = false;
  Map<String, dynamic>? _selectedBookingData;

  @override
  void initState() {
    super.initState();
    if (widget.facility['isAppointmentBased'] == true && widget.facility['type'] != 'restaurant') {
      _fetchSlots();
    }
  }

  Future<void> _fetchSlots() async {
    setState(() => _loading = true);
    final slots = await _reservationService.getSlots(widget.facility['id'].toString(), DateTime.now());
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
          'Tesis: ${widget.facility['name']}\nMasa: ${_selectedBookingData!['tableId']}\nKişi: ${_selectedBookingData!['guests']}\nRezervasyonunuz oluşturuldu.',
          style: const TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tamam')),
        ],
      ),
    );
  }

  Future<void> _handleSlotClick(Map<String, dynamic> slot) async {
    if (slot['isAvailable'] != true) return;
    
    setState(() => _actionLoading = true);
    final userId = widget.authService.loggedInUser?.id ?? '';
    
    final locked = await _reservationService.lockSlot(widget.facility['id'].toString(), slot['startTime'], slot['endTime'], userId);
    if (!mounted) return;
    
    if (locked) {
      bool? confirm = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return AlertDialog(
            backgroundColor: AppTheme.bgCard,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Randevuyu Onayla', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
            content: Text(
              'Tesis: ${widget.facility['name']}\nSaat: ${_reservationService.formatTime(slot['startTime'])}\n\nOnaylamak için aşağıdaki butona basınız.',
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç', style: TextStyle(color: AppTheme.textSecondary))),
              ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Kesinleştir')),
            ],
          );
        }
      );
      
      if (confirm == true) {
         final success = await _reservationService.confirmReservation(widget.facility['id'].toString(), slot['startTime'], userId);
         if (!mounted) return;
         if (success) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Randevunuz Başarıyla Oluşturuldu!'), backgroundColor: AppTheme.success));
         } else {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Süreniz dolmuş olabilir. Tekrar deneyin.'), backgroundColor: AppTheme.danger));
         }
      }
    } else {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Üzgünüz, bu saat dilimi başkası tarafından seçildi.'), backgroundColor: AppTheme.danger));
    }
    
    setState(() => _actionLoading = false);
    await _fetchSlots();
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
            Text(widget.facility['name'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.gold)),
            const SizedBox(height: 12),
            Text(
              widget.facility['desc'] ?? 'Tesisimiz en iyi hizmeti vermek için belirli saatler aralığında hizmet sağlamaktadır.',
              style: const TextStyle(color: AppTheme.textSecondary, height: 1.6, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesCard() {
    final services = widget.facility['services'] as List<dynamic>? ?? [];
    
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
          const Text('Hizmet & Menü', style: TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border),
          if (services.isEmpty)
             const Padding(
               padding: EdgeInsets.symmetric(vertical: 20),
               child: Text('Hizmet bilgisi bulunamadı.', style: TextStyle(color: AppTheme.textMuted)),
             ),
          ...services.map((s) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(s['name'] ?? '', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500))),
                Text('${s['price'].toStringAsFixed(2)} TL', style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold)),
              ],
            ),
          )),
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
            color: isAvailable ? Colors.white.withOpacity(0.05) : Colors.red.withOpacity(0.2),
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
    bool isRestaurant = widget.facility['type'] == 'restaurant';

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
            widget.facility['isAppointmentBased'] ? 'Randevu Saatleri' : 'Hizmet Bilgisi', 
            style: const TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 24),
          if (!widget.facility['isAppointmentBased'])
             const Padding(
               padding: EdgeInsets.symmetric(vertical: 16.0),
               child: Text('Bu tesis geliş sırasına göre hizmet vermektedir.', style: TextStyle(color: AppTheme.textSecondary, height: 1.5)),
             )
          else if (isRestaurant)
             Column(
               children: [
                 RestaurantBookingWidget(
                    facilityName: widget.facility['name'],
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
             const Text('Uygun slot bulunamadı.', style: TextStyle(color: AppTheme.textMuted))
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
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          SingleChildScrollView(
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
                           Expanded(flex: 1, child: _buildServicesCard()),
                           const SizedBox(width: 24),
                           Expanded(flex: 2, child: _buildBookingCard()),
                         ],
                       );
                    }
                    return Column(
                      children: [
                        _buildServicesCard(),
                        const SizedBox(height: 24),
                        _buildBookingCard(),
                      ],
                    );
                  }
                ),
              ],
            ),
          ),
          if (_actionLoading)
            Container(color: Colors.black54, child: const Center(child: CircularProgressIndicator(color: AppTheme.gold))),
        ],
      ),
    );
  }
}

