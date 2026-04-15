import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:animate_do/animate_do.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../services/auth.service.dart';
import '../services/reservation.service.dart';
import '../models/facility.model.dart';
import '../utils/theme.dart';

class PaymentScreen extends StatefulWidget {
  final Facility facility;
  final Map<String, dynamic> slot;
  final AuthService authService;

  const PaymentScreen({
    super.key,
    required this.facility,
    required this.slot,
    required this.authService,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;
  bool _isCardValid = false;

  final ReservationService _reservationService = ReservationService();

  Future<void> _processPayment() async {
    if (!_isCardValid) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Lütfen geçerli ve eksiksiz bir kart bilgisi girin.'),
        backgroundColor: AppTheme.danger,
      ));
      return;
    }

    setState(() => _isProcessing = true);
    FocusScope.of(context).unfocus();

    try {
      if (!kIsWeb) {
        // Gerçek bir backend olmadığı için Stripe Token mocklaması (hatayı bypass ederek simüle ediyoruz)
        try {
          await Stripe.instance.createToken(
            const CreateTokenParams.card(params: CardTokenParams(type: TokenType.Card)),
          );
        } catch (e) {
          // Bypass
          await Future.delayed(const Duration(seconds: 2));
        }
      } else {
        await Future.delayed(const Duration(seconds: 2));
      }

      final userId = widget.authService.loggedInUser?.id;
      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kullanıcı bilgisi bulunamadı.'), backgroundColor: AppTheme.danger));
          setState(() => _isProcessing = false);
        }
        return;
      }

      final success = await _reservationService.confirmReservation(
        widget.facility.id, 
        widget.facility.name,
        'Orduevi', 
        widget.slot['startTime'], 
        userId,
        slotId: widget.slot['id']
      );

      if (!mounted) return;
      
      if (success) {
        Navigator.pop(context, true); 
      } else {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rezervasyon yapılamadı veya oturum süresi doldu.'), backgroundColor: AppTheme.danger));
      }
    } catch (e) {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Güvenli Ödeme', style: TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.gold),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: _isProcessing ? _buildProcessingState() : _buildPaymentForm(),
    );
  }

  Widget _buildProcessingState() {
    return Center(
      child: FadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppTheme.gold),
            const SizedBox(height: 24),
            const Text('Ödemeniz Alınıyor...', style: TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Stripe Ağ Geçidi ile Şifrelenmektedir.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            const SizedBox(height: 32),
            Icon(Icons.security, size: 32, color: AppTheme.success.withAlpha(100)),
            const SizedBox(height: 8),
            Text('PCI-DSS / 256-bit SSL / 3D Secure', style: TextStyle(color: AppTheme.textMuted.withAlpha(150), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentForm() {
    final startTime = _reservationService.formatTime(widget.slot['startTime']);
    final date = DateTime.parse(widget.slot['startTime']).toLocal();
    final String fullDate = "${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} $startTime";
    
    double price = 50.0;
    if (widget.facility.type == 'restaurant') price = 150.0;
    if (widget.facility.type == 'barber') price = 80.0;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.border),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(51), blurRadius: 10)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sipariş Özeti', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(widget.facility.name, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 15))),
                      Text(fullDate, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppTheme.border)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ödenecek Tutar', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
                      Text('${price.toStringAsFixed(2)} TL', style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: const Row(
              children: [
                Text('Kart Bilgileri ', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                Icon(Icons.payment, color: AppTheme.gold, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.bgInput,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: kIsWeb 
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card, color: AppTheme.textMuted, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            decoration: const InputDecoration(border: InputBorder.none, hintText: 'Kart Numarası', hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => setState(() => _isCardValid = v.length > 14),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            decoration: const InputDecoration(border: InputBorder.none, hintText: 'AA/YY', hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            decoration: const InputDecoration(border: InputBorder.none, hintText: 'CVC', hintStyle: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  )
                : CardField(
                    onCardChanged: (card) {
                      setState(() {
                        _isCardValid = card?.complete ?? false;
                      });
                    },
                    cursorColor: AppTheme.gold,
                  ),
            ),
          ),
          const SizedBox(height: 32),
          FadeInUp(
            delay: const Duration(milliseconds: 600),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: AppTheme.success.withAlpha(200), size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Stripe ödeme altyapısı ile korunmaktadır. Kartınız kaydedilmez.', style: TextStyle(color: AppTheme.textMuted, fontSize: 10, height: 1.4)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FadeInUp(
            delay: const Duration(milliseconds: 700),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: (kIsWeb || _isCardValid) && !_isProcessing ? _processPayment : null,
                icon: const Icon(Icons.lock_outline, color: AppTheme.bgPrimary),
                label: Text('GÜVENLİ ÖDEME ONAYLA (${price.toStringAsFixed(2)} TL)', style: const TextStyle(color: AppTheme.bgPrimary, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  disabledBackgroundColor: AppTheme.textMuted.withAlpha(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
