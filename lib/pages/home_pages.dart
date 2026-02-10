import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

// --- 1. MODEL DATA ---
class Book {
  final String id;
  final String title;
  final String author;
  final String image;
  final String description;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.image,
    required this.description,
  });
}

// --- 2. HALAMAN UTAMA (HOME) ---
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150,
            floating: true,
            pinned: true,
            backgroundColor: Colors.blue[800],
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Perpustakaan Arzy', 
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blue[900]!, Colors.blue[700]!],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rekomendasi Buku',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('Temukan bacaan favoritmu hari ini',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                ],
              ),
            ),
          ),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('books').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const SliverFillRemaining(child: Center(child: Text("Belum ada koleksi buku.")));
              }

              final docs = snapshot.data!.docs;
              return SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      var data = docs[index].data() as Map<String, dynamic>;
                      Book book = Book(
                        id: docs[index].id,
                        title: data['title'] ?? 'No Title',
                        author: data['author'] ?? 'No Author',
                        image: data['image'] ?? '',
                        description: data['description'] ?? 'Sinopsis belum tersedia untuk buku ini.',
                      );

                      return _buildBookCard(context, book);
                    },
                    childCount: docs.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(BuildContext context, Book book) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => BookDetailPage(book: book)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GANTI GAMBAR JADI ICON ELEGANT
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Icon(Icons.menu_book_rounded, size: 60, color: Colors.blue[300]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(book.author, style: TextStyle(color: Colors.blue[700], fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3. HALAMAN DETAIL (ICON VERSION) ---
class BookDetailPage extends StatefulWidget {
  final Book book;
  const BookDetailPage({super.key, required this.book});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  bool isBorrowed = false;
  String? currentTransactionId;

  @override
  void initState() {
    super.initState();
    _checkStatusPermanen();
  }

  void _checkStatusPermanen() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String namaSiswa = user.email!.split('@')[0];
      final snapshot = await FirebaseFirestore.instance
          .collection('transaksi')
          .where('bukuJudul', isEqualTo: widget.book.title)
          .where('siswa', isEqualTo: namaSiswa)
          .where('status', isEqualTo: 'Dipinjam')
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          isBorrowed = true;
          currentTransactionId = snapshot.docs.first.id;
        });
      }
    }
  }

  void _handleAction() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    String namaSiswa = user.email!.split('@')[0];

    if (!isBorrowed) {
      DocumentReference doc = await FirebaseFirestore.instance.collection('transaksi').add({
        'siswa': namaSiswa,
        'bukuJudul': widget.book.title,
        'status': 'Dipinjam',
        'tanggalPinjam': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'tanggalKembaliTarget': DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 7))),
      });
      setState(() { isBorrowed = true; currentTransactionId = doc.id; });
    } else {
      await FirebaseFirestore.instance.collection('transaksi').doc(currentTransactionId).update({
        'status': 'Dikembalikan',
        'tanggalKembaliAktual': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      });
      setState(() { isBorrowed = false; currentTransactionId = null; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // HEADER ICON AREA
          Container(
            height: MediaQuery.of(context).size.height * 0.4,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue[800]!, Colors.blue[400]!],
              ),
            ),
            child: Center(
              child: Icon(Icons.auto_stories_rounded, size: 120, color: Colors.white.withOpacity(0.8)),
            ),
          ),

          // DETAIL CONTENT
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.35),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.book.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                      const SizedBox(height: 8),
                      Text("Oleh: ${widget.book.author}", style: TextStyle(color: Colors.blue[800], fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 35),
                      const Text("Sinopsis", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(widget.book.description, 
                          style: const TextStyle(fontSize: 15, height: 1.7, color: Colors.black54),
                          textAlign: TextAlign.justify),
                      const SizedBox(height: 140),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // BACK BUTTON
          Positioned(
            top: 50, 
            left: 20, 
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              ),
            )
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(25, 10, 25, 30),
        color: Colors.white,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isBorrowed ? Colors.redAccent : Colors.blue[800],
            minimumSize: const Size(double.infinity, 65),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: _handleAction,
          child: Text(isBorrowed ? "JANGAN LUPA DI PINJAM YA" : "PINJAM AKU DI SEBELAH YA", 
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1)),
        ),
      ),
    );
  }
}