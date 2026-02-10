import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_arzy/pages/kelola_transaksi.dart';
import 'login_pages.dart';
import 'kelola_data_buku.dart';
import 'kelola_anggota.dart';

class HomeAdmin extends StatefulWidget {
  const HomeAdmin({super.key});

  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('Admin Panel', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue[900],
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BOX HEADER BANNER ---
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[700]!, Colors.blue[400]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.admin_panel_settings, color: Colors.white, size: 40),
                  const SizedBox(height: 16),
                  const Text(
                    'Dashboard Admin',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Manajemen Perpustakaan Arzy',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                "Menu Utama",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
              ),
            ),

            // --- MENU ITEMS ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  _buildMenuCard(
                    context,
                    title: 'Kelola Data Buku',
                    subtitle: 'Menambahkan, mengedit, dan menghapus buku',
                    icon: Icons.book_rounded,
                    color: Colors.indigo,
                    page: const KelolaDataBuku(),
                  ),
                  const SizedBox(height: 25), 
                  _buildMenuCard(
                    context,
                    title: 'Kelola Anggota',
                    subtitle: 'Mengelola Anggota Perpustakaan',
                    icon: Icons.people_alt_rounded,
                    color: Colors.teal,
                    page: const KelolaAnggota(),
                  ),
                  const SizedBox(height: 25),
                  _buildMenuCard(
                    context,
                    title: 'Kelola Transaksi',
                    subtitle: 'Pantau pinjaman & pengembalian',
                    icon: Icons.receipt_long_rounded,
                    color: Colors.orange[800]!,
                    page: const KelolaTransaksi(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- BAGIAN: HANYA ICON (MINIMALIST FOOTER) ---
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                "Koleksi Populer",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
              ),
            ),

            const SizedBox(height: 16),

            Center(
              child: Wrap(
                spacing: 20, // Jarak horizontal antar icon
                runSpacing: 20,
                children: [
                  _buildSimpleIcon(Icons.auto_stories_rounded, Colors.blue),
                  _buildSimpleIcon(Icons.menu_book_rounded, Colors.purple),
                  _buildSimpleIcon(Icons.library_books_rounded, Colors.orange),
                  _buildSimpleIcon(Icons.collections_bookmark_rounded, Colors.pink),
                  _buildSimpleIcon(Icons.import_contacts_rounded, Colors.teal),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // WIDGET HELPER: Menu Card Utama
  Widget _buildMenuCard(BuildContext context,
      {required String title,
      required String subtitle,
      required IconData icon,
      required Color color,
      required Widget page}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey[300]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // WIDGET HELPER: Simple Icon Circle
  Widget _buildSimpleIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
  }
}