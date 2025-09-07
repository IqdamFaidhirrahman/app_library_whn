import 'package:flutter/material.dart';
import 'package:library_whn/screens/detail_buku.dart';
import 'package:library_whn/services/koleksi_service.dart';
import 'package:library_whn/models/koleksi.dart';

class DaftarBuku extends StatefulWidget {
  const DaftarBuku({super.key});

  @override
  State<DaftarBuku> createState() => _DaftarBukuState();
}

class _DaftarBukuState extends State<DaftarBuku> {
  String searchQuery = '';
  String selectedKategori = 'Semua';
  late Future<List<Koleksi>> futureBooks;
  List<Koleksi> allBooks = [];
  List<String> kategoriList = ['Semua']; // default
  bool isKategoriReady = false;

  @override
  void initState() {
    super.initState();
    futureBooks = KoleksiService.fetchByKategori("buku").then((books) {
      allBooks = books;

      // Ambil topik unik dari semua buku
      final topikSet = <String>{};
      for (var b in allBooks) {
        if ((b.topik).isNotEmpty) topikSet.add(b.topik);
      }

      // Update kategoriList hanya sekali di sini
      kategoriList = ['Semua', ...topikSet];
      isKategoriReady = true;

      setState(() {}); // update UI setelah kategori siap
      return books; // tetap return agar futureBooks berisi data
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            // SEARCH + DROPDOWN
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildSearchBox(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: _buildDropdown()),
                ],
              ),
            ),

            // LIST BUKU
            Expanded(
              child: FutureBuilder<List<Koleksi>>(
                future: futureBooks,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF135EA2)));
                  } else if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                        child: Text("Tidak ada buku ditemukan"));
                  } else {
                    final filteredBooks = allBooks.where((b) {
                      final cocokKategori = selectedKategori == 'Semua' ||
                          b.topik == selectedKategori;
                      final cocokSearch =
                          (b.judul.toLowerCase()).contains(searchQuery) ||
                              (b.penulis.toLowerCase()).contains(searchQuery);
                      return cocokKategori && cocokSearch;
                    }).toList();

                    return _buildBookList(filteredBooks);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 pisahkan widget kecil biar rapi
  Widget _buildSearchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() {
            searchQuery = value.toLowerCase();
          });
        },
        decoration: const InputDecoration(
          hintText: "Cari buku...",
          border: InputBorder.none,
          icon: Icon(Icons.search, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedKategori,
          isExpanded: true,
          items: kategoriList.map((category) {
            return DropdownMenuItem<String>(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedKategori = value!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildBookList(List<Koleksi> books) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: books.length,
      separatorBuilder: (_, __) => Divider(color: Colors.grey[300]),
      itemBuilder: (context, index) {
        final book = books[index];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailBuku(book: book),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Sampul
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: (book.sampul ?? "").isNotEmpty
                      ? Image.network(
                          book.sampul!,
                          width: 80,
                          height: 120,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 80,
                              height: 120,
                              color: Colors.grey[300],
                              child: const Icon(Icons.broken_image,
                                  color: Colors.grey),
                            );
                          },
                        )
                      : Container(
                          width: 80,
                          height: 120,
                          color: Colors.grey[300],
                          child: const Icon(Icons.book, color: Colors.grey),
                        ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.topik,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF7D7E80))),
                      const SizedBox(height: 4),
                      Text(book.judul,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1C1D1F))),
                      const SizedBox(height: 4),
                      Text(book.penulis,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.black87)),
                    ],
                  ),
                ),

                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        );
      },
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
            'Daftar Buku',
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
