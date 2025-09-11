import '../models/koleksi.dart';
import '../../core/api/api_client.dart';

class KoleksiRepository {
  final ApiClient apiClient;

  KoleksiRepository({required this.apiClient});

  /// Ambil koleksi berdasarkan kategori (misalnya: buku, jurnal, skripsi)
  Future<List<Koleksi>> getByKategori(String kategori) async {
    final data = await apiClient.get("/api/koleksi/kategori/$kategori");

    if (data is List) {
      return data.map((json) => Koleksi.fromJson(json)).toList();
    } else {
      throw Exception("Format data koleksi tidak valid");
    }
  }

  /// Ambil detail koleksi berdasarkan kode
  Future<Koleksi> getByKode(String kode) async {
    final data = await apiClient.get("/api/koleksi/$kode");
    return Koleksi.fromJson(data);
  }

  /// Ajukan peminjaman buku
  Future<void> ajukanPeminjaman({
    required String nrm,
    required String kode,
    required String tanggalPengambilan,
  }) async {
    final body = {
      "nrm": nrm,
      "kode": kode,
      "tanggal_pengambilan": tanggalPengambilan,
    };

    await apiClient.post("/api/pengajuan", body);
  }
}
