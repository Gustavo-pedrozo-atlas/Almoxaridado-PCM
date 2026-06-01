import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/login_screen.dart';
import 'widgets/app_shell.dart';
import 'utils/app_theme.dart';
import 'services/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa o ServiceLocator
  serviceLocator.initialize();
  
  runApp(
    const ProviderScope(
      child: AlmoxarifadoPCMApp(),
    ),
  );
}

class AlmoxarifadoPCMApp extends StatefulWidget {
  const AlmoxarifadoPCMApp({super.key});

  @override
  State<AlmoxarifadoPCMApp> createState() => _AlmoxarifadoPCMAppState();
}

class _AlmoxarifadoPCMAppState extends State<AlmoxarifadoPCMApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atlas PCM Enterprise',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
      ],
      locale: const Locale('pt', 'BR'),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginScreen(onLogin: () => Navigator.pushReplacementNamed(context, '/app')),
        '/app': (context) => AppShell(themeMode: _themeMode, onToggleTheme: _toggleTheme),
      },
    );
  }
}
