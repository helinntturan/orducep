import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'services/auth.service.dart';
import 'utils/theme.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter_stripe/flutter_stripe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    Stripe.publishableKey = 'pk_test_TYooMQauvdEDq54NiTphI7jx'; // Stripe Official Testing Key
    await Stripe.instance.applySettings();
  }
  final authService = AuthService();
  await authService.initAuth();
  runApp(OrduCepApp(authService: authService));
}

class OrduCepApp extends StatelessWidget {
  final AuthService authService;
  
  const OrduCepApp({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OrduCep Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: SplashScreen(authService: authService),
    );
  }
}
