import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth.service.dart';
import 'screens/login_screen.dart';
import 'screens/orduevi_selection_screen.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const OrduCepApp(),
    ),
  );
}

class OrduCepApp extends StatelessWidget {
  const OrduCepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OrduCep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: Consumer<AuthService>(
        builder: (context, authService, _) {
          // Giriş yapılmışsa tesis seçim ekranına, yapılmamışsa giriş ekranına yönlendir
          if (authService.isAuthenticated) {
            return OrdueviSelectionScreen(authService: authService);
          }
          return LoginScreen(authService: authService);
        },
      ),
    );
  }
}
