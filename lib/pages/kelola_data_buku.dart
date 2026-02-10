import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_admin.dart';

class KelolaDataBuku extends StatefulWidget {
  const KelolaDataBuku({super.key});

  @override
  State<KelolaDataBuku> createState() => _KelolaDataBukuState();
}

class _KelolaDataBukuState extends State<KelolaDataBuku> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  // FUNGSI TAMBAH DATA (Sync dengan key 'stok')
  Future<void> _tambahBukuKeFirestore(Map<String, dynamic> data) async {
    await _firestore.collection('books').add(data);
  }

  // FUNGSI UPDATE DATA
  Future<void> _updateBukuFirestore(String docId, Map<String, dynamic> data) async {
    await _firestore.collection('books').doc(docId).update(data);
  }

  // FUNGSI HAPUS DATA
  Future<void> _hapusBukuFirestore(String docId) async {
    await _firestore.collection('books').doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Data Buku', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => const HomeAdmin())),
        ),
      ),
      body: Column(
        children: [
          // SEARCH BAR & TOMBOL TAMBAH
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[800],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) =>
                        setState(() => searchQuery = value.toLowerCase()),
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Cari judul buku...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _showTambahBukuDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[400],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          // LIST BUKU
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('books').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs.where((doc) {
                  final judul = doc['title'].toString().toLowerCase();
                  return judul.contains(searchQuery);
                }).toList();

                if (docs.isEmpty) return const Center(child: Text("stok buku kosong."));

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;
                    String docId = docs[index].id;
                    int stok = data['stok'] ?? 0; // Menggunakan key 'stok'

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: _buildImagePreview(data['image']),
                        title: Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['author']),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: stok > 0 ? Colors.green[50] : Colors.red[50],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                "Stok: $stok",
                                style: TextStyle(
                                  color: stok > 0 ? Colors.green[800] : Colors.red[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_note_rounded, color: Colors.blue),
                              onPressed: () => _showEditBukuDialog(docId, data),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_sweep_rounded, color: Colors.red),
                              onPressed: () => _showHapusBukuDialog(docId, data['title']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget Preview Gambar
  Widget _buildImagePreview(dynamic imageUrl) {
    return Container(
      width: 60, height: 80,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: (imageUrl != null && imageUrl.toString().isNotEmpty)
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
              ),
            )
          : const Icon(Icons.book, color: Colors.blue),
    );
  }

  // --- DIALOG TAMBAH ---
  void _showTambahBukuDialog() {
    final judulC = TextEditingController();
    final pengarangC = TextEditingController();
    final stokC = TextEditingController();
    final imageC = TextEditingController();

    _buildBookDialog("Tambah Buku Baru", "Simpan", () async {
      if (judulC.text.isNotEmpty) {
        await _tambahBukuKeFirestore({
          'title': judulC.text,
          'author': pengarangC.text,
          'stok': int.tryParse(stokC.text) ?? 0,
          'image': imageC.text.trim(),
        });
        if (mounted) Navigator.pop(context);
      }
    }, judulC, pengarangC, stokC, imageC);
  }

  // --- DIALOG EDIT ---
  void _showEditBukuDialog(String docId, Map<String, dynamic> data) {
    final judulC = TextEditingController(text: data['title']);
    final pengarangC = TextEditingController(text: data['author']);
    final stokC = TextEditingController(text: data['stok'].toString());
    final imageC = TextEditingController(text: data['image']);

    _buildBookDialog("Edit Data Buku", "Update", () async {
      await _updateBukuFirestore(docId, {
        'title': judulC.text,
        'author': pengarangC.text,
        'stok': int.tryParse(stokC.text) ?? 0,
        'image': imageC.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    }, judulC, pengarangC, stokC, imageC);
  }

  // Helper UI untuk Dialog
  void _buildBookDialog(String title, String btnText, Function() onSave, 
      TextEditingController c1, TextEditingController c2, TextEditingController c3, TextEditingController c4) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: c1, decoration: const InputDecoration(labelText: 'Judul Buku', prefixIcon: Icon(Icons.book))),
              TextField(controller: c2, decoration: const InputDecoration(labelText: 'Pengarang', prefixIcon: Icon(Icons.person))),
              TextField(controller: c3, decoration: const InputDecoration(labelText: 'Jumlah Stok', prefixIcon: Icon(Icons.inventory)), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(onPressed: onSave, child: Text(btnText)),
        ],
      ),
    );
  }

  void _showHapusBukuDialog(String docId, String judul) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi Hapus"),
        content: Text("Yakin ingin menghapus buku '$judul'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              _hapusBukuFirestore(docId);
              Navigator.pop(context);
            },
            child: const Text("Hapus"),
          )
        ],
      ),
    );
  }
}