import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/koleksi.dart';
import 'koleksi_event.dart';
import 'koleksi_state.dart';
import '../../data/repositories/koleksi_repository.dart';

class KoleksiBloc extends Bloc<KoleksiEvent, KoleksiState> {
  final KoleksiRepository repository;

  KoleksiBloc(this.repository) : super(KoleksiInitial()) {
    on<GetKoleksiByKategori>(_onFetchKoleksi);
    on<AjukanPeminjaman>(_onAjukanPeminjaman);
  }

  Future<void> _onFetchKoleksi(
    GetKoleksiByKategori event,
    Emitter<KoleksiState> emit,
  ) async {
    try {
      final result = await repository.getByKategori(event.kategori);

      if (state is KoleksiLoaded) {
        final current = Map<String, List<Koleksi>>.from(
          (state as KoleksiLoaded).koleksiByKategori,
        );
        current[event.kategori] = result;
        emit(KoleksiLoaded(current));
      } else {
        emit(KoleksiLoaded({event.kategori: result}));
      }
    } catch (e) {
      emit(KoleksiError(e.toString()));
    }
  }

  Future<void> _onAjukanPeminjaman(
      AjukanPeminjaman event, Emitter<KoleksiState> emit) async {
    emit(KoleksiLoading());
    try {
      await repository.ajukanPeminjaman(
        nrm: event.nrm,
        kode: event.kode,
        tanggalPengambilan: event.tanggalPengambilan,
      );
      emit(PeminjamanSuccess());
    } catch (e) {
      emit(PeminjamanFailure(e.toString()));
    }
  }
}
