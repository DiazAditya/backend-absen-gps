import 'dart:async';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'api_service.dart';
import '../utils/permission_utils.dart';
import '../utils/notification_helper.dart';

class BackgroundServiceInstance {
  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true, // Menampilkan notifikasi agar tidak dimatikan sistem Android
        notificationChannelId: 'my_foreground',
        initialNotificationTitle: 'Absensi Otomatis Aktif',
        initialNotificationContent: 'Memantau lokasi kantor...',
      ),
      iosConfiguration: IosConfiguration(),
    );
  }
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  // 1. Inisialisasi notifikasi saat background service dimulai
  await NotificationHelper.init();
  
  // Variabel untuk mencatat status terakhir agar tidak absen berulang kali (State Management sederhana)
  String lastStatus = ""; 

  // Menjalankan pengecekan setiap 5 menit
  Timer.periodic(const Duration(minutes: 5), (timer) async {
    try {
      // 2. Ambil data kantor dari API Laravel
      final office = await ApiService().getOfficeInfo();
      
      if (office.isEmpty) return; // Jika data kantor gagal diambil, lewati perulangan ini

      // 3. Ambil lokasi terkini user (high accuracy)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );

      // 4. Hitung jarak antara HP dan Kantor (konversi ke double jika perlu)
      double officeLat = double.parse(office['latitude'].toString());
      double officeLon = double.parse(office['longitude'].toString());
      double officeRadius = double.parse(office['radius'].toString());

      double distance = LocationHelper.calculateDistance(
        position.latitude, 
        position.longitude, 
        officeLat, 
        officeLon
      );

      // 5. LOGIKA OTOMATIS: Hanya kirim API jika ada PERUBAHAN status lokasi
      
      // CASE: User baru masuk ke radius kantor
      if (distance <= officeRadius && lastStatus != "masuk") {
        await ApiService().submitAttendance(position.latitude, position.longitude, 'in');
        
        await NotificationHelper.showNotification(
          title: "Absen Masuk Berhasil",
          body: "Sistem mendeteksi Anda telah sampai di ${office['name']}."
        );
        
        lastStatus = "masuk";
        
      } 
      // CASE: User baru meninggalkan radius kantor
      else if (distance > officeRadius && lastStatus == "masuk") {
        await ApiService().submitAttendance(position.latitude, position.longitude, 'out');
        
        await NotificationHelper.showNotification(
          title: "Absen Pulang Berhasil",
          body: "Sistem mendeteksi Anda telah meninggalkan area kantor."
        );
        
        lastStatus = "keluar";
      }

    } catch (e) {
      // Log error jika terjadi kegagalan (misal: internet mati atau GPS tidak aktif)
      print("Background Service Error: $e");
    }
  });
}