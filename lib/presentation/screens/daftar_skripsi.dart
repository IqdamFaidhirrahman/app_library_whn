import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../logic/koleksi/koleksi_bloc.dart';
import '../../logic/koleksi/koleksi_event.dart';
import '../../logic/koleksi/koleksi_state.dart';

class DaftarSkripsi extends StatefulWidget {
  const DaftarSkripsi({super.key});

  @override
  State<DaftarSkripsi> createState() => _DaftarSkripsiState();
}

class _DaftarSkripsiState extends State<DaftarSkripsi> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<KoleksiBloc>().add(const GetKoleksiByKategori("skripsi"));
    _searchController.addListener(() {
      setState(() => searchQuery = _searchController.text.toLowerCase());
    });
  }

  Future<void> _openPDF(String? url) async {
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File PDF tidak tersedia")),
      );
      return;
    }
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw "Tidak bisa membuka PDF";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: _buildHeader(context),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: "Cari skripsi disini...",
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey),
                ),
              ),
            ),
          ),

          // List Skripsi via Bloc
          Expanded(
            child: BlocBuilder<KoleksiBloc, KoleksiState>(
              builder: (context, state) {
                if (state is KoleksiLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is KoleksiError) {
                  return Center(child: Text("Error: ${state.message}"));
                } else if (state is KoleksiLoaded) {
                  final allSkripsi = state.koleksiByKategori['skripsi'] ?? [];
                  final filtered = allSkripsi.where((s) {
                    final title = s.judul.toLowerCase();
                    final author = s.penulis.toLowerCase();
                    return title.contains(searchQuery) ||
                        author.contains(searchQuery);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                        child: Text("Tidak ada skripsi ditemukan"));
                  }

                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final skripsi = filtered[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            title: Text(
                              skripsi.judul,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(skripsi.penulis,
                                    style: const TextStyle(fontSize: 12)),
                                Text(
                                  "${skripsi.penerbit ?? '-'} (${skripsi.tahun ?? '-'})",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                            trailing: GestureDetector(
                              onTap: () => _openPDF(skripsi.filePdf),
                              child: const Icon(Icons.picture_as_pdf,
                                  size: 32, color: Colors.blue),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildHeader(BuildContext context) {
  return Container(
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
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const Text(
            'Daftar Skripsi',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFFAFAFA),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 40), // biar sejajar
        ],
      ),
    ),
  );
}
