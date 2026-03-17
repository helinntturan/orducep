import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/user.model.dart';
import '../services/auth.service.dart';
import '../utils/theme.dart';
import 'orduevi_selection_screen.dart';
import 'admin_screen.dart';

class LoginScreen extends StatefulWidget {
  final AuthService authService;
  const LoginScreen({super.key, required this.authService});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLoginMode = true;
  bool isRelative = false;
  bool isLoading = false;
  
  final TextEditingController _tcController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final RegisterForm _registerForm = RegisterForm(
    identityNumber: '', password: '', firstName: '', lastName: '',
    relation: '', ownerTcNo: '', ownerFirstName: '', ownerLastName: '', ownerRank: '',
  );

  @override
  void initState() {
    super.initState();
  }

  void navigateToNextScreen() {
    if (widget.authService.userRole == 'admin') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminScreen(authService: widget.authService)));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrdueviSelectionScreen(authService: widget.authService)));
    }
  }

  Future<void> _handleLogin(String role) async {
    setState(() => isLoading = true);
    final result = await widget.authService.login(_tcController.text.trim(), _passwordController.text.trim(), role);
    setState(() => isLoading = false);

    if (result == 'success') {
      navigateToNextScreen();
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result), backgroundColor: AppTheme.danger));
    }
  }

  Future<void> _handleRegister() async {
    setState(() => isLoading = true);
    final result = await widget.authService.register(_registerForm, isRelative);
    setState(() => isLoading = false);

    if (result == 'success') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kayıt başarıyla tamamlandı! Giriş yapabilirsiniz.'), backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating));
      setState(() {
        isLoginMode = true;
        _tcController.text = _registerForm.identityNumber;
        _passwordController.clear();
      });
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result), backgroundColor: AppTheme.danger, behavior: SnackBarBehavior.floating));
    }
  }

  Widget _buildTextField({required String hintText, bool isPassword = false, required Function(String) onChanged, TextEditingController? controller, TextInputType? keyboardType, int? maxLength}) {
     return TextField(
        controller: controller,
        onChanged: onChanged,
        obscureText: isPassword,
        keyboardType: keyboardType,
        maxLength: maxLength,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hintText,
          counterText: '',
          filled: true,
          fillColor: Colors.black.withOpacity(0.3),
        ),
     );
  }

  Widget _buildButton({required String label, required VoidCallback onPressed, bool isPrimary = true}) {
     if (!isPrimary) {
        return TextButton(
          onPressed: onPressed,
          child: Text(label, style: const TextStyle(color: AppTheme.gold)),
        );
     }
     return ElevatedButton(
       onPressed: isLoading ? () {} : onPressed,
       style: ElevatedButton.styleFrom(
         minimumSize: const Size(double.infinity, 54),
         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
       ),
       child: isLoading 
         ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: AppTheme.bgPrimary, strokeWidth: 2))
         : Text(label),
     );
  }

  Widget _buildLoginBox() {
    return Column(
      children: [
        _buildTextField(hintText: 'T.C. Kimlik No', controller: _tcController, keyboardType: TextInputType.number, maxLength: 11, onChanged: (v){}),
        const SizedBox(height: 16),
        _buildTextField(hintText: 'Şifre', controller: _passwordController, isPassword: true, onChanged: (v){}),
        const SizedBox(height: 32),
        _buildButton(label: 'GİRİŞ YAP', onPressed: () => _handleLogin('user')),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildButton(label: 'Yönetici Girişi', isPrimary: false, onPressed: () => _handleLogin('admin'))),
            const SizedBox(width: 12),
            Expanded(child: _buildButton(label: 'Yeni Hesap', isPrimary: false, onPressed: () => setState(() => isLoginMode = false))),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisterBox() {
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('KİŞİSEL BİLGİLER', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
                const SizedBox(height: 16),
                _buildTextField(hintText: 'Ad *', onChanged: (v) => _registerForm.firstName = v),
                const SizedBox(height: 12),
                _buildTextField(hintText: 'Soyad *', onChanged: (v) => _registerForm.lastName = v),
                const SizedBox(height: 12),
                _buildTextField(hintText: 'T.C. Kimlik Numarası *', keyboardType: TextInputType.number, maxLength: 11, onChanged: (v) => _registerForm.identityNumber = v),
                
                const SizedBox(height: 24),
                const Text('HAK SAHİPLİĞİ', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
                const SizedBox(height: 16),
                Row(
                  children: [
                     Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: !isRelative ? AppTheme.gold : Colors.white.withOpacity(0.05),
                          foregroundColor: !isRelative ? AppTheme.bgPrimary : AppTheme.textPrimary,
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: () => setState(() { isRelative = false; _registerForm.relation = 'Kendisi'; }),
                        child: const Text('Kendisi', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isRelative ? AppTheme.gold : Colors.white.withOpacity(0.05),
                          foregroundColor: isRelative ? AppTheme.bgPrimary : AppTheme.textPrimary,
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: () => setState(() { isRelative = true; _registerForm.relation = ''; }),
                        child: const Text('Yakını', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),

                if (isRelative) ...[
                  const SizedBox(height: 24),
                  _buildTextField(hintText: 'Yakınlık Derecesi (Örn: Eşi)', onChanged: (v) => _registerForm.relation = v),
                  const SizedBox(height: 24),
                  const Text('ASIL HAK SAHİBİ BİLGİLERİ', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
                  const SizedBox(height: 16),
                  _buildTextField(hintText: 'Hak Sahibi T.C. *', keyboardType: TextInputType.number, maxLength: 11, onChanged: (v) => _registerForm.ownerTcNo = v),
                  const SizedBox(height: 12),
                  _buildTextField(hintText: 'Hak Sahibi Ad *', onChanged: (v) => _registerForm.ownerFirstName = v),
                  const SizedBox(height: 12),
                  _buildTextField(hintText: 'Hak Sahibi Soyad *', onChanged: (v) => _registerForm.ownerLastName = v),
                   const SizedBox(height: 12),
                  _buildTextField(hintText: 'Hak Sahibi Rütbe *', onChanged: (v) => _registerForm.ownerRank = v),
                ],

                const SizedBox(height: 24),
                const Text('GÜVENLİK', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
                const SizedBox(height: 16),
                _buildTextField(hintText: 'Şifre Belirle *', isPassword: true, onChanged: (v) => _registerForm.password = v),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildButton(label: 'KAYDI TAMAMLA', onPressed: _handleRegister),
        const SizedBox(height: 12),
        _buildButton(label: 'Girişe Dön', isPrimary: false, onPressed: () => setState(() => isLoginMode = true)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/login_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.bgPrimary.withOpacity(0.7),
                    AppTheme.bgPrimary.withOpacity(0.9),
                    AppTheme.bgPrimary,
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/logo.png', height: 80),
                        const SizedBox(height: 20),
                        const Text('ORDUCEP', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 8, color: AppTheme.textPrimary)),
                        const SizedBox(height: 8),
                        Text('YÖNETİM SİSTEMİ', style: TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: AppTheme.gold.withOpacity(0.8))),
                        const SizedBox(height: 40),
                        isLoginMode ? _buildLoginBox() : _buildRegisterBox(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
