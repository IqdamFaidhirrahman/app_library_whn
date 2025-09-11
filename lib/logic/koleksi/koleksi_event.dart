import 'package:equatable/equatable.dart';

abstract class KoleksiEvent extends Equatable {
  const KoleksiEvent();

  @override
  List<Object?> get props => [];
}

class GetKoleksiByKategori extends KoleksiEvent {
  final String kategori; // contoh: buku, jurnal, skripsi
  const GetKoleksiByKategori(this.kategori);

  @override
  List<Object?> get props => [kategori];
}

class AjukanPeminjaman extends KoleksiEvent {
  final String nrm;
  final String kode;
  final String tanggalPengambilan;

  const AjukanPeminjaman({
    required this.nrm,
    required this.kode,
    required this.tanggalPengambilan,
  });

  @override
  List<Object?> get props => [nrm, kode, tanggalPengambilan];
}
