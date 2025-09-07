import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/koleksi_service.dart';
import '../models/koleksi.dart'; // ada model Koleksi

class DaftarSkripsi extends StatefulWidget {
  const DaftarSkripsi({super.key});

  @override
  State<DaftarSkripsi> createState() => _DaftarSkripsiState();
}

class _DaftarSkripsiState extends State<DaftarSkripsi> {
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Koleksi>> futureSkripsi;
  List<Koleksi> allSkripsi = [];
  List<Koleksi> filteredList = [];

  @override
  void initState() {
    super.initState();
    futureSkripsi = KoleksiService.fetchByKategori("skripsi");
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredList = allSkripsi.where((s) {
        final title = s.judul.toLowerCase();
        final author = s.penulis.toLowerCase();
        return title.contains(query) || author.contains(query);
      }).toList();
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
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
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
              ],
            ),
          ),

          // List Skripsi
          Expanded(
            child: FutureBuilder<List<Koleksi>>(
              future: futureSkripsi,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                      child: Text("Error: ${snapshot.error.toString()}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                      child: Text("Tidak ada skripsi ditemukan"));
                } else {
                  allSkripsi = snapshot.data!;
                  if (filteredList.isEmpty && _searchController.text.isEmpty) {
                    filteredList = allSkripsi;
                  }

                  return ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final jurnal = filteredList[index];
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
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            title: Text(
                              jurnal.judul,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text(jurnal.penulis,
                                    style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(
                                  "${jurnal.penerbit ?? '-'} (${jurnal.tahun ?? '-'})",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                            trailing: GestureDetector(
                              onTap: () => _openPDF(jurnal.filePdf),
                              child: const Icon(
                                Icons.picture_as_pdf,
                                size: 32, // diperbesar
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );

                }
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
