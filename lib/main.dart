import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/attendance_provider.dart';
import 'providers/timetable_provider.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force dark system UI
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0A0A0A),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Initialize local storage
  final storage = StorageService();
  await storage.init();

  // Initialize providers
  final attendanceProvider = AttendanceProvider(storage);
  await attendanceProvider.init();

  final timetableProvider = TimetableProvider(storage);
  await timetableProvider.init();

  // Initialize daily notifications (8 PM Mon–Sat)
  await NotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: attendanceProvider),
        ChangeNotifierProvider.value(value: timetableProvider),
      ],
      child: const DeadBunkersSocietyApp(),
    ),
  );
}
