import 'package:flutter/material.dart';
import '../services/auth.service.dart';
import '../services/reservation.service.dart';
import '../utils/theme.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AuthService authService;

  const ProfileScreen({super.key, required this.authService});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ReservationService _reservationService = ReservationService();
  List<dynamic> _reservations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchReservations();
  }

  Future<void> _fetchReservations() async {
    final userId = widget.authService.loggedInUser?.id ?? '';
    if (userId.isNotEmpty) {
      final res = await _reservationService.getMyReservations(userId);
      if (mounted) {
        setState(() {
          _reservations = res;
          _loading = false;
        });
      }
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _cancelReservation(String resId) async {
    final success = await _reservationService.cancelReservation(resId);
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Randevunuz iptal edildi.'), backgroundColor: AppTheme.success));
        _fetchReservations();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İptal işlemi başarısız. Lütfen tekrar deneyin.'), backgroundColor: AppTheme.danger));
      }
    }
  }

  void _logout() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)),
      (route) => false,
    );
  }

  Widget _buildPersonalInfoCard() {
    final user = widget.authService.loggedInUser;
    if (user == null) return const SizedBox.shrink();
    
    String maskedTc = user.identityNumber;
    if (maskedTc.length == 11) {
      maskedTc = '${maskedTc.substring(0, 3)}****${maskedTc.substring(7)}';
    }

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person, color: AppTheme.gold, size: 20),
              SizedBox(width: 8),
              Text('Kişisel Bilgiler', style: TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border),
          const SizedBox(height: 16),
          _buildInfoRow('Ad Soyad', '${user.firstName} ${user.lastName}'),
          const SizedBox(height: 16),
          _buildInfoRow('T.C. Kimlik No', maskedTc),
          const SizedBox(height: 16),
          _buildInfoRow('Hak Sahipliği', user.relation),
          
          if (user.relation != 'Kendisi' && user.ownerFirstName != null) ...[
            const SizedBox(height: 16),
            _buildInfoRow('Hak Sahibi', '${user.ownerFirstName} ${user.ownerLastName}'),
            const SizedBox(height: 16),
            _buildInfoRow('Hak Sahibi Rütbe', user.ownerRank ?? '-'),
          ]
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildReservationsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(28),
            child: Row(
              children: [
                Icon(Icons.event_available, color: AppTheme.gold, size: 20),
                SizedBox(width: 8),
                Text('Randevularım', style: TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: AppTheme.gold)))
          else if (_reservations.isEmpty)
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(
                child: Text('Henüz randevunuz bulunmamaktadır.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              ),
            )
          else
            Column(
              children: _reservations.map((res) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(res['facilityName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on, color: AppTheme.gold, size: 12),
                                const SizedBox(width: 4),
                                Expanded(child: Text(res['ordueviName'], style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12), overflow: TextOverflow.ellipsis)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.access_time, color: AppTheme.gold, size: 12),
                                const SizedBox(width: 4),
                                Text('${res['date']} - ${_reservationService.formatTime(res['startTime'])}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () => _cancelReservation(res['id'].toString()),
                        style: TextButton.styleFrom(foregroundColor: AppTheme.danger, padding: EdgeInsets.zero),
                        child: const Text('İPTAL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                );
              }).toList(),
            )
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool dialogLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Şifre Değiştir', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentPasswordController,
                obscureText: true,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Mevcut Şifre', labelStyle: TextStyle(color: AppTheme.textSecondary)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Yeni Şifre', labelStyle: TextStyle(color: AppTheme.textSecondary)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Yeni Şifre (Tekrar)', labelStyle: TextStyle(color: AppTheme.textSecondary)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: dialogLoading ? null : () => Navigator.pop(ctx),
              child: const Text('İptal', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: dialogLoading ? null : () async {
                if (newPasswordController.text != confirmPasswordController.text) {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Yeni şifreler uyuşmuyor.'), backgroundColor: AppTheme.danger));
                   return;
                }
                setDialogState(() => dialogLoading = true);
                final result = await widget.authService.changePassword(currentPasswordController.text, newPasswordController.text);
                setDialogState(() => dialogLoading = false);
                
                if (mounted) {
                   if (result == 'success') {
                     Navigator.pop(ctx);
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Şifreniz başarıyla güncellendi.'), backgroundColor: AppTheme.success));
                   } else {
                     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result), backgroundColor: AppTheme.danger));
                   }
                }
              },
              child: dialogLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.authService.loggedInUser == null) {
      return const Center(child: Text('Kullanıcı bilgisi bulunamadı.', style: TextStyle(color: AppTheme.textMuted)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPersonalInfoCard(),
          const SizedBox(height: 24),
          _buildReservationsCard(),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showChangePasswordDialog,
              icon: const Icon(Icons.lock_outline),
              label: const Text('ŞİFRE DEĞİŞTİR'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.gold,
                side: const BorderSide(color: AppTheme.gold),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('GÜVENLİ ÇIKIŞ'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.danger,
                side: const BorderSide(color: AppTheme.danger),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
