import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/koleksi.dart';

class KoleksiService {
  static const String baseUrl = AppConfig.baseUrl;

  /// Ambil koleksi berdasarkan kategori
  static Future<List<Koleksi>> fetchByKategori(String kategori) async {
    final response = await http.get(
      Uri.parse("$baseUrl/api/koleksi/kategori/$kategori"),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Koleksi.fromJson(json)).toList();
    } else {
      throw Exception("Gagal mengambil data $kategori: ${response.body}");
    }
  }

  /// Ambil semua koleksi
  static Future<List<Koleksi>> fetchAll() async {
    final response = await http.get(Uri.parse("$baseUrl/api/koleksi"));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Koleksi.fromJson(json)).toList();
    } else {
      throw Exception("Gagal mengambil semua koleksi: ${response.body}");
    }
  }

  /// Ajukan peminjaman buku
  static Future<bool> ajukanPeminjaman({
    required String nrm,
    required String tanggalPengambilan,
    required String kode,
  }) async {
    final url = Uri.parse("$baseUrl/api/pengajuan");

    final Map<String, dynamic> body = {
      "nrm": nrm,
      "kode": kode,
      "tanggal_pengambilan": tanggalPengambilan,
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      final errorMessage = response.body.isNotEmpty
          ? response.body
          : "Gagal mengajukan peminjaman";
      throw Exception(errorMessage);
    }
  }
}
