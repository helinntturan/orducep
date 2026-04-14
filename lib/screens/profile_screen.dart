import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show File;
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
  bool _notifReservation = true;
  bool _notifAnnouncement = true;
  String _selectedAvatar = 'assets/logo.png';
  Uint8List? _customAvatarBytes;
  String? _customAvatarPath;

  @override
  void initState() {
    super.initState();
    _fetchReservations();
  }

  double get _profileCompletion {
    final user = widget.authService.loggedInUser;
    if (user == null) return 0;
    int filled = 0;
    if (user.firstName.isNotEmpty) filled++;
    if (user.lastName.isNotEmpty) filled++;
    if (user.identityNumber.isNotEmpty) filled++;
    if (user.relation.isNotEmpty) filled++;
    return filled / 4;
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
    HapticFeedback.mediumImpact();
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginScreen(authService: widget.authService)),
      (route) => false,
    );
  }

  void _showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Profil Resmi Seçin', style: TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _avatarOption('assets/logo.png'),
                _avatarOption('assets/orduevi.png'),
                _avatarOption('assets/barber.png'),
                _avatarOption('assets/restaurant.png'),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    final picker = ImagePicker();
                    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      if (kIsWeb) {
                        final bytes = await image.readAsBytes();
                        setState(() {
                          _customAvatarBytes = bytes;
                          _customAvatarPath = null;
                        });
                      } else {
                        setState(() {
                          _customAvatarPath = image.path;
                          _customAvatarBytes = null;
                        });
                      }
                      if (mounted) Navigator.pop(ctx);
                    }
                  } catch (e) {
                    debugPrint('Fotoğraf seçme hatası: $e');
                  }
                },
                icon: const Icon(Icons.photo_library),
                label: const Text('Cihazdan Fotoğraf Seç'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold.withAlpha(20),
                  foregroundColor: AppTheme.gold,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _avatarOption(String path) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAvatar = path;
          _customAvatarBytes = null;
          _customAvatarPath = null;
        });
        Navigator.pop(context);
        HapticFeedback.lightImpact();
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _selectedAvatar == path ? AppTheme.gold : Colors.transparent, width: 2),
        ),
        child: CircleAvatar(radius: 30, backgroundImage: AssetImage(path), backgroundColor: AppTheme.bgInput),
      ),
    );
  }

  Widget _buildProfileCompletion() {
    final pct = _profileCompletion;
    final isComplete = pct >= 1.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isComplete ? AppTheme.success.withAlpha(80) : AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isComplete ? 'Profiliniz Tamamlandı ✓' : 'Profil Tamamlama',
                style: TextStyle(
                  color: isComplete ? AppTheme.success : AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                '%${(pct * 100).toInt()}',
                style: TextStyle(
                  color: isComplete ? AppTheme.success : AppTheme.gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppTheme.border,
              color: isComplete ? AppTheme.success : AppTheme.gold,
              minHeight: 6,
            ),
          ),
          if (!isComplete) ...[
            const SizedBox(height: 8),
            const Text('Profil bilgilerini tamamlamak için kişisel bilgiler bölümünü inceleyin.', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
          ],
        ],
      ),
    );
  }

  Widget _buildNotificationCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(51), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(28, 20, 28, 12),
            child: Row(
              children: [
                Icon(Icons.notifications_outlined, color: AppTheme.gold, size: 20),
                SizedBox(width: 8),
                Text('Bildirim Tercihleri', style: TextStyle(color: AppTheme.gold, fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          SwitchListTile(
            activeColor: AppTheme.gold,
            title: const Text('Randevu Bildirimleri', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: const Text('Randevu onayı ve hatırlatıcılar.', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            value: _notifReservation,
            onChanged: (val) { HapticFeedback.selectionClick(); setState(() => _notifReservation = val); },
          ),
          SwitchListTile(
            activeColor: AppTheme.gold,
            title: const Text('Duyuru Bildirimleri', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
            subtitle: const Text('Yeni duyurular ve etkinlikler.', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            value: _notifAnnouncement,
            onChanged: (val) { HapticFeedback.selectionClick(); setState(() => _notifAnnouncement = val); },
          ),
        ],
      ),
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
          BoxShadow(color: Colors.black.withAlpha(51), blurRadius: 10, offset: const Offset(0, 4)),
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
          BoxShadow(color: Colors.black.withAlpha(51), blurRadius: 10, offset: const Offset(0, 4)),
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
          FadeInDown(
            child: Center(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.gold, width: 2),
                      boxShadow: [BoxShadow(color: AppTheme.gold.withAlpha(51), blurRadius: 20)],
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: AppTheme.bgInput,
                      backgroundImage: _customAvatarBytes != null
                          ? MemoryImage(_customAvatarBytes!) as ImageProvider
                          : _customAvatarPath != null
                              ? FileImage(File(_customAvatarPath!)) as ImageProvider
                              : AssetImage(_selectedAvatar),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showAvatarPicker,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: AppTheme.gold, shape: BoxShape.circle),
                        child: const Icon(Icons.edit, size: 16, color: AppTheme.bgPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Profil Tamamlama
          FadeInDown(
            delay: const Duration(milliseconds: 80),
            child: _buildProfileCompletion(),
          ),
          const SizedBox(height: 32),
          FadeInUp(delay: const Duration(milliseconds: 200), child: _buildPersonalInfoCard()),
          const SizedBox(height: 24),
          FadeInUp(delay: const Duration(milliseconds: 300), child: _buildNotificationCard()),
          const SizedBox(height: 24),
          FadeInUp(delay: const Duration(milliseconds: 400), child: _buildReservationsCard()),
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
