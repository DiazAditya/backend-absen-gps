import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Import GPS
import '../core/services/api_service.dart';      // Import Service yang tadi dibuat

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false; // Untuk indikator loading

  // --- TEMPATKAN FUNGSI DI SINI (Di dalam State Class) ---
  Future<void> prosesAbsen(String status) async {
    setState(() => _isLoading = true); // Mulai loading

    try {
      // 1. Cek & Minta Izin Lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        // 2. Ambil Koordinat HP
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);

        // 3. Kirim ke API Service (Laravel)
        final result = await ApiService().submitAttendance(
            position.latitude, position.longitude, status);
        
        // 4. Tampilkan Pesan Hasil dari Laravel
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Berhasil')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Izin lokasi ditolak")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
    } finally {
      setState(() => _isLoading = false); // Matikan loading
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Absensi GPS")),
      body: Center(
        child: _isLoading 
          ? CircularProgressIndicator() // Tampilkan loading jika sedang proses
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => prosesAbsen('in'), // PANGGIL DI SINI
                  child: Text("Absen Masuk"),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => prosesAbsen('out'), // PANGGIL DI SINI
                  child: Text("Absen Pulang"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ],
            ),
      ),
    );
  }
}