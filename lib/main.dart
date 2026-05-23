import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/robot_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/splash_screen.dart';
import 'services/auto_update_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AutoUpdateService().startAutoSync();
  runApp(const AgriRobotApp());
}

class AgriRobotApp extends StatelessWidget {
  const AgriRobotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RobotProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        title: 'Smart Agri Robot',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF121212),
          primaryColor: Colors.green,
          colorScheme: const ColorScheme.dark(
            primary: Colors.green,
            secondary: Colors.greenAccent,
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
