import 'package:equatable/equatable.dart';
import '../../data/models/koleksi.dart';

abstract class KoleksiState extends Equatable {
  const KoleksiState();

  @override
  List<Object?> get props => [];
}

class KoleksiInitial extends KoleksiState {}

class KoleksiLoading extends KoleksiState {}

class KoleksiLoaded extends KoleksiState {
  final Map<String,
  List<Koleksi>> koleksiByKategori;


  const KoleksiLoaded(this.koleksiByKategori);

  @override
  List<Object?> get props => [koleksiByKategori];
}

class KoleksiError extends KoleksiState {
  final String message;
  const KoleksiError(this.message);

  @override
  List<Object?> get props => [message];
}

class PeminjamanSuccess extends KoleksiState {}

class PeminjamanFailure extends KoleksiState {
  final String message;
  const PeminjamanFailure(this.message);

  @override
  List<Object?> get props => [message];
}
