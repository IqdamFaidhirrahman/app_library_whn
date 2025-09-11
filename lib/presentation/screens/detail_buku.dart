import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:library_whn/data/models/koleksi.dart';
import 'package:library_whn/logic/koleksi/koleksi_bloc.dart';
import 'package:library_whn/logic/koleksi/koleksi_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailBuku extends StatefulWidget {
  final Koleksi book;
  const DetailBuku({super.key, required this.book});

  @override
  State<DetailBuku> createState() => _DetailBukuState();
}

class _DetailBukuState extends State<DetailBuku> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _tanggalController = TextEditingController();
  String? _nrm;

  @override
  void initState() {
    super.initState();
    _loadMahasiswa();
  }

  Future<void> _loadMahasiswa() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaController.text = prefs.getString('namam') ?? "";
      _nrm = prefs.getString('nrm') ?? "20251901002";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Cover
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        widget.book.sampul ??
                            "https://via.placeholder.com/200x280.png?text=No+Image",
                        height: 280,
                        width: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 280,
                          width: 200,
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image,
                              size: 50, color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Judul
                    Text(
                      widget.book.judul,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // Penulis
                    Text(
                      "Oleh ${widget.book.penulis}",
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    // Info tambahan
                    Card(
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _infoItem("Penerbit", widget.book.kode),
                            _divider(),
                            _infoItem('Status', widget.book.status ?? "-"),
                            _divider(),
                            _infoItem("Lokasi", widget.book.lokasi ?? "-"),
                            _divider(),
                            _infoItem("Topik", widget.book.topik),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Deskripsi
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Deskripsi",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.book.deskripsi ?? "Tidak ada deskripsi",
                      textAlign: TextAlign.justify,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF135EA2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => _showPeminjamanDialog(context),
            child: const Text(
              'Ajukan Peminjaman',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      decoration: const BoxDecoration(
        color: Color(0xFF135EA2),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: ShapeDecoration(
                color: const Color(0xFFFAFAFA),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                shadows: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const Text(
              'Detail Buku',
              style: TextStyle(
                color: Color(0xFFFAFAFA),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  // Widget Info
  Widget _infoItem(String title, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _divider() {
    return Container(height: 30, width: 1, color: Colors.grey[300]);
  }

  // Dialog Ajukan Peminjaman
  void _showPeminjamanDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text(
              "Ajukan Peminjaman",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nama
                TextField(
                  controller: _namaController,
                  cursorColor: const Color(0xFF135EA2),
                  decoration: InputDecoration(
                    labelText: "Nama",
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF135EA2)),
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Tanggal Pengambilan
                TextField(
                  controller: _tanggalController,
                  readOnly: true,
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: dialogContext,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (pickedDate != null) {
                      _tanggalController.text =
                          DateFormat('yyyy-MM-dd').format(pickedDate);
                    }
                  },
                  cursorColor: const Color(0xFF135EA2),
                  decoration: InputDecoration(
                    labelText: "Tanggal Pengambilan",
                    suffixIcon: const Icon(Icons.calendar_today,
                        color: Color(0xFF135EA2)),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF135EA2)),
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              isLoading
                  ? const SizedBox(
                      width: 35,
                      height: 35,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Color(0xFF135EA2),
                      ),
                    )
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF135EA2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () async {
                        if (_nrm == null || _tanggalController.text.isEmpty) {
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            const SnackBar(
                              content:
                                  Text("Data mahasiswa/tanggal belum lengkap"),
                            ),
                          );
                          return;
                        }

                        final navigator = Navigator.of(dialogContext);
                        final messenger = ScaffoldMessenger.of(parentContext);

                        setState(() => isLoading = true);
                        try {
                          // kirim ke Bloc
                          context.read<KoleksiBloc>().add(
                                AjukanPeminjaman(
                                  nrm: _nrm!,
                                  kode: widget.book.kode,
                                  tanggalPengambilan: _tanggalController.text,
                                ),
                              );

                          if (!mounted) return;

                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(
                                content: Text("Peminjaman berhasil diajukan!")),
                          );

                          _tanggalController.clear();
                        } catch (e) {
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text("Error: $e")),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => isLoading = false);
                        }
                      },
                      child: const Text("Ajukan",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          )),
                    ),
            ],
          ),
        );
      },
    );
  }
}
