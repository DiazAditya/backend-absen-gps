import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String baseUrl = "http://10.0.2.2:8000/api"; // Sesuaikan dengan kondisi Anda

  // 1. Fungsi Login
  Future<bool> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {'Accept': 'application/json'},
      body: {
        'email': email,
        'password': password,
        'device_name': 'flutter_mobile',
      },
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      // Simpan token ke memori HP
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']);
      return true;
    }
    return false;
  }

  // 2. Fungsi Kirim Absensi
  Future<Map<String, dynamic>> submitAttendance(double lat, double lon, String status) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');

    final response = await http.post(
      Uri.parse("$baseUrl/attendance"),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token', // Mengirim kunci akses
      },
      body: {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'status': status,
      },
    );

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getOfficeInfo() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? token = prefs.getString('token');

  try {
    final response = await http.get(
      Uri.parse("$baseUrl/office-info"), // Ini endpoint yang kita buat di Laravel
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal mengambil data kantor');
    }
  } catch (e) {
    print("Error: $e");
    return {};
  }
}
}