import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:library_whn/logic/koleksi/koleksi_bloc.dart';
import 'package:library_whn/logic/koleksi/koleksi_event.dart';
import 'package:library_whn/logic/koleksi/koleksi_state.dart';
import 'package:library_whn/presentation/screens/daftar_buku.dart';
import 'package:library_whn/presentation/screens/daftar_jurnal.dart';
import 'package:library_whn/presentation/screens/daftar_skripsi.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<KoleksiBloc>();
    bloc.add(const GetKoleksiByKategori("buku"));
    bloc.add(const GetKoleksiByKategori("jurnal"));
    bloc.add(const GetKoleksiByKategori("skripsi"));
  }

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: AspectRatio(
              aspectRatio: 402 / 297,
              child: SvgPicture.asset(
                'assets/LogoWHN.svg',
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          Column(
            children: [
              _buildHeader(context),
              _buildSearchBar(),
              Expanded(
                child: ListView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    _buildBlocMenuItem(
                      context,
                      kategori: "buku",
                      icon: Icons.book_outlined,
                      title: "Buku",
                      suffix: "Buku",
                      onTap: () => _navigateTo(context, const DaftarBuku()),
                    ),
                    _buildBlocMenuItem(
                      context,
                      kategori: "jurnal",
                      icon: Icons.article_outlined,
                      title: "Jurnal",
                      suffix: "Jurnal",
                      onTap: () => _navigateTo(context, const DaftarJurnal()),
                    ),
                    _buildBlocMenuItem(
                      context,
                      kategori: "skripsi",
                      icon: Icons.description_outlined,
                      title: "Dokumen Skripsi",
                      suffix: "Dokumen Skripsi",
                      onTap: () => _navigateTo(context, const DaftarSkripsi()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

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
              'Layanan Perpustakaan',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFAFAFA),
                fontSize: 18,
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 40), // Spacer
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const TextField(
          decoration: InputDecoration(
            hintText: 'Cari...',
            prefixIcon: Icon(Icons.search, size: 20),
            border: InputBorder.none,
            contentPadding: EdgeInsets.only(top: 8),
          ),
        ),
      ),
    );
  }

  Widget _buildBlocMenuItem(
    BuildContext context, {
    required String kategori,
    required IconData icon,
    required String title,
    required String suffix,
    required VoidCallback onTap,
  }) {
    return BlocBuilder<KoleksiBloc, KoleksiState>(
      bloc: BlocProvider.of<KoleksiBloc>(context),
      builder: (context, state) {
        int count = 0;
        if (state is KoleksiLoaded) {
          count = state.koleksiByKategori[kategori]?.length ?? 0;
        }
        return _buildMenuItem(
          icon: icon,
          title: title,
          subtitle: "Tersedia $count $suffix.",
          onTap: onTap,
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey, width: 0.5),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Icon(icon, size: 28, color: Colors.black),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }
}
