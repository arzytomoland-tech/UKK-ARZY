import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ukk_arzy/models.dart' hide User; 
import 'package:ukk_arzy/models/book_models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookDetailPage extends StatefulWidget {
  final Book book;
  const BookDetailPage({super.key, required this.book});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  int currentStock = 0; 
  int borrowDays = 1; 
  bool isProcessing = false;
  bool isUserBorrowingThisBook = false;
  String? currentTransactionId;

  @override
  void initState() {
    super.initState();
    _fetchBookData();
  }

  void _fetchBookData() async {
    final User? user = FirebaseAuth.instance.currentUser;
    
    final bookSnapshot = await FirebaseFirestore.instance
        .collection('books')
        .where('title', isEqualTo: widget.book.title)
        .get();

    if (user != null) {
      String namaSiswa = _getNameFromEmail(user.email!);
      final transSnapshot = await FirebaseFirestore.instance
          .collection('transaksi')
          .where('bukuJudul', isEqualTo: widget.book.title)
          .where('siswa', isEqualTo: namaSiswa)
          .where('status', isEqualTo: 'Dipinjam')
          .get();

      setState(() {
        if (transSnapshot.docs.isNotEmpty) {
          isUserBorrowingThisBook = true;
          currentTransactionId = transSnapshot.docs.first.id;
        } else {
          isUserBorrowingThisBook = false;
          currentTransactionId = null;
        }
      });
    }

    if (bookSnapshot.docs.isNotEmpty) {
      setState(() {
        currentStock = bookSnapshot.docs.first.data()['stok'] ?? 0;
      });
    }
  }

  String _getNameFromEmail(String email) {
    return email.split('@')[0];
  }

  // WIDGET HELPER: Menampilkan Icon Buku jika gambar error/kosong
  Widget _buildBookCover() {
    return Container(
      height: 240,
      width: 180,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: widget.book.image.isNotEmpty
            ? Image.network(
                widget.book.image,
                fit: BoxFit.cover,
                // Jika URL salah atau internet mati, tampilkan Icon
                errorBuilder: (context, error, stackTrace) => _placeholderIcon(),
              )
            : _placeholderIcon(),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.menu_book_rounded, size: 80, color: Colors.blue[300]),
        const SizedBox(height: 10),
        Text("No Cover", style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _borrowBook() async {
    if (currentStock <= 0) {
      _showSnackBar("Maaf, stok habis!");
      return;
    }
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => isProcessing = true);
    try {
      String namaSiswa = _getNameFromEmail(user.email!);
      DateTime tglPinjam = DateTime.now();
      DateTime tglTarget = tglPinjam.add(Duration(days: borrowDays));

      final bookSnapshot = await FirebaseFirestore.instance
          .collection('books').where('title', isEqualTo: widget.book.title).get();
      DocumentReference bookRef = bookSnapshot.docs.first.reference;

      WriteBatch batch = FirebaseFirestore.instance.batch();
      DocumentReference transRef = FirebaseFirestore.instance.collection('transaksi').doc();
      
      batch.set(transRef, {
        'siswa': namaSiswa,
        'nis': user.uid.substring(0, 5),
        'bukuJudul': widget.book.title,
        'tanggalPinjam': DateFormat('yyyy-MM-dd').format(tglPinjam),
        'tanggalKembaliTarget': DateFormat('yyyy-MM-dd').format(tglTarget),
        'tanggalKembaliAktual': '',
        'status': 'Dipinjam',
      });

      batch.update(bookRef, {'stok': FieldValue.increment(-1)});
      await batch.commit();
      _fetchBookData();
      _showSnackBar("Berhasil meminjam buku!");
    } catch (e) {
      _showSnackBar("Error: $e");
    } finally {
      setState(() => isProcessing = false);
    }
  }

  void _returnBook() async {
    if (currentTransactionId == null) return;
    setState(() => isProcessing = true);
    try {
      final bookSnapshot = await FirebaseFirestore.instance
          .collection('books').where('title', isEqualTo: widget.book.title).get();
      DocumentReference bookRef = bookSnapshot.docs.first.reference;

      WriteBatch batch = FirebaseFirestore.instance.batch();
      DocumentReference transRef = FirebaseFirestore.instance.collection('transaksi').doc(currentTransactionId);
      
      batch.update(transRef, {
        'status': 'Dikembalikan',
        'tanggalKembaliAktual': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      });

      batch.update(bookRef, {'stok': FieldValue.increment(1)});
      await batch.commit();
      _fetchBookData();
      _showSnackBar("Buku telah dikembalikan!");
    } catch (e) {
      _showSnackBar("Error: $e");
    } finally {
      setState(() => isProcessing = false);
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Detail Buku", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true, elevation: 0, backgroundColor: Colors.white, foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _buildBookCover()), // Menggunakan widget cover baru
              const SizedBox(height: 30),
              Text(widget.book.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(widget.book.author, style: TextStyle(fontSize: 18, color: Colors.grey[600])),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: currentStock > 0 ? Colors.blue[50] : Colors.red[50],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(Icons.inventory_2_rounded, color: currentStock > 0 ? Colors.blue : Colors.red),
                    const SizedBox(width: 12),
                    Text("Tersedia: $currentStock Buku", 
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: currentStock > 0 ? Colors.blue[800] : Colors.red[800])),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              if (isUserBorrowingThisBook) ...[
                _buildActionButton(
                  title: isProcessing ? "Memproses..." : "Kembalikan Buku",
                  icon: Icons.assignment_return_rounded,
                  color: Colors.orange[800]!,
                  onPressed: isProcessing ? null : _returnBook,
                ),
              ] else ...[
                const Text("Durasi Pinjam", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: borrowDays,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    filled: true, fillColor: Colors.grey[100],
                  ),
                  items: List.generate(7, (i) => DropdownMenuItem(value: i+1, child: Text("${i+1} Hari"))),
                  onChanged: (v) => setState(() => borrowDays = v!),
                ),
                const SizedBox(height: 20),
                _buildActionButton(
                  title: isProcessing ? "Memproses..." : (currentStock > 0 ? "Pinjam Sekarang" : "Stok Habis"),
                  icon: Icons.shopping_cart_checkout_rounded,
                  color: Colors.blue[700]!,
                  onPressed: (currentStock > 0 && !isProcessing) ? _borrowBook : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({required String title, required IconData icon, required Color color, VoidCallback? onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18),
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}