// Model Koleksi umum
class Koleksi {
  final String kode;
  final String kategori; // buku / jurnal / skripsi
  final String topik;
  final String judul;
  final String penulis;
  final String? penerbit;
  final String? tahun;
  final String? lokasi;
  final String? deskripsi;
  final String? sampul;
  final String? status;
  final String? filePdf;

  Koleksi({
    required this.kode,
    required this.kategori,
    required this.topik,
    required this.judul,
    required this.penulis,
    required this.penerbit,
    required this.tahun,
    required this.lokasi,
    required this.deskripsi,
    required this.sampul,
    required this.status,
    required this.filePdf,
  });

  factory Koleksi.fromJson(Map<String, dynamic> json) {
    return Koleksi(
      kode: json['kode'],
      kategori: json['kategori'] ?? "", // penting untuk filter
      topik: json['topik'],
      judul: json['judul'] ?? "",
      penulis: json['penulis'],
      penerbit: json['penerbit'],
      tahun: json['tahun_terbit']?.toString(),
      lokasi: json['lokasi'],
      deskripsi: json['deskripsi'],
      sampul: json['sampul'],
      status: json['status'],
      filePdf: json['file_pdf'],
    );
  }
}
