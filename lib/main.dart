import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pickleball_app/providers/auth_provider.dart';
import 'package:pickleball_app/providers/court_provider.dart';
import 'package:pickleball_app/providers/booking_provider.dart';
import 'package:pickleball_app/providers/queue_provider.dart';
import 'package:pickleball_app/providers/equipment_provider.dart';
import 'package:pickleball_app/screens/splash_screen.dart';
import 'package:pickleball_app/utils/theme.dart';
import 'package:pickleball_app/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CourtProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => QueueProvider()),
        ChangeNotifierProvider(create: (_) => EquipmentProvider()),
      ],
      child: MaterialApp(
        title: 'Pickleball Court Management',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}