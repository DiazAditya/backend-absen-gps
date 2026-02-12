import 'package:flutter/material.dart';
import '/screens/login_screen.dart';
import 'core/services/background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


void main() async {
  runApp(MyApp());

  WidgetsFlutterBinding.ensureInitialized();
  await BackgroundServiceInstance.initializeService(); // Aktifkan mesin otomatis
  runApp(MyApp());
  
  // Minta izin notifikasi untuk Android 13+
  await FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  await BackgroundServiceInstance.initializeService();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Attendance',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginScreen(), // Set halaman awal ke Login
      debugShowCheckedModeBanner: false,
    );
  }
}