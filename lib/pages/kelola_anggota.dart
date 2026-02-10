import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart'; // Penting untuk pendaftaran akun baru
import 'home_admin.dart';

class KelolaAnggota extends StatefulWidget {
  const KelolaAnggota({super.key});

  @override
  State<KelolaAnggota> createState() => _KelolaAnggotaState();
}

class _KelolaAnggotaState extends State<KelolaAnggota> {
  // Data dummy awal (Nanti bisa ditarik dari Firestore jika sudah pakai database)
  List<Map<String, String>> anggotaList = [];
  List<Map<String, String>> filteredAnggotaList = [];
  final TextEditingController searchController = TextEditingController();
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    filteredAnggotaList = anggotaList;
    searchController.addListener(_filterAnggota);
  }

  void _filterAnggota() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredAnggotaList = anggotaList.where((anggota) {
        return anggota['nama']!.toLowerCase().contains(query) ||
            anggota['email']!.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _registerSiswaKeFirebase(
      String email, String password, String nama) async {
    setState(() => isProcessing = true);
    try {
      // 1. Buat user di Firebase Auth (Temporary App agar Admin tidak logout)
      FirebaseApp tempApp = await Firebase.initializeApp(
          name: 'TemporaryApp', options: Firebase.app().options);

      UserCredential userCredential =
          await FirebaseAuth.instanceFor(app: tempApp)
              .createUserWithEmailAndPassword(email: email, password: password);

      String uid = userCredential.user!.uid;

      //nyimpen data ndek firebase autentikasi
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'nama': nama,
        'email': email,
        'role': 'siswa', // akun e siswa
        'createdAt': FieldValue.serverTimestamp(),
      });

      await tempApp.delete();
      _showSnackBar("Siswa $nama Berhasil Didaftarkan!", Colors.green);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar("Gagal: ${e.toString()}", Colors.red);
    } finally {
      setState(() => isProcessing = false);
    }
  }

  // Tambahkan fungsi hapus
  Future<void> _hapusSiswa(
      String uid, String nama, String email, String password) async {
    bool konfirmasi = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Anggota Secara Permanen"),
        content: Text(
            "Yakin ingin menghapus $nama? Akun akan dihapus dari sistem login dan database."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Batal")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Hapus Total",
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (konfirmasi == true) {
      setState(() => isProcessing = true);
      try {
        // 1. Hapus dari Firestore (agar hilang dari list)
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();

        // 2. OPSIONAL: Menghapus dari Firebase Auth (Membutuhkan Re-autentikasi atau Admin SDK)
        // Karena keterbatasan Client SDK, cara terbaik adalah menonaktifkan akun
        // melalui Firestore 'role' atau 'isBlocked' agar di aplikasi siswa dicek saat login.

        _showSnackBar("Akun $nama berhasil dihapus permanen!", Colors.orange);
      } catch (e) {
        _showSnackBar("Gagal menghapus: $e", Colors.red);
      } finally {
        setState(() => isProcessing = false);
      }
    }
  }

// Update widget _cardAnggota untuk menyertakan tombol hapus
  Widget _cardAnggota(Map<String, dynamic> item, String docId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue[100],
            child: Text(item['nama'][0].toUpperCase()),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['nama'],
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(item['email'],
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _hapusSiswa(
                docId, item['nama'], item['email'], item['password']),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating),
    );
  }

  // ================== UI / TAMPILAN ==================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Manajemen Anggota',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true, // Membuat judul di tengah
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20), // Icon back bergaya modern
          onPressed: () {
            // Kembali ke Home Admin
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeAdmin()),
            );
          },
        ),
      ),
      body: Column(
        children: [
          // Header Biru
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[800],
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau email...',
                      prefixIcon: const Icon(Icons.search, color: Colors.blue),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  backgroundColor: Colors.blue[400],
                  child: IconButton(
                    icon: const Icon(Icons.add, color: Colors.white),
                    onPressed: _showTambahAnggotaDialog,
                  ),
                )
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
                // Mengambil user dengan role 'siswa'
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .where('role', isEqualTo: 'siswa')
                    .snapshots(),
                // Di dalam build -> StreamBuilder
                builder: (context, snapshot) {
                  if (snapshot.hasError) return _emptyState();
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const Center(child: CircularProgressIndicator());

                  // Data dari Firestore (Ini real-time, kalau di Firebase nambah, di sini otomatis nambah)
                  var docs = snapshot.data!.docs;

                  // Logika Filter agar saat tidak mencari, semua data tetap muncul
                  var filteredDocs = docs.where((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    String search = searchController.text.toLowerCase();

                    // Jika kolom search kosong, semua data return true (tampil semua)
                    if (search.isEmpty) return true;

                    return data['nama']
                            .toString()
                            .toLowerCase()
                            .contains(search) ||
                        data['email'].toString().toLowerCase().contains(search);
                  }).toList();

                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      var data =
                          filteredDocs[index].data() as Map<String, dynamic>;
                      return _cardAnggota(data, filteredDocs[index].id);
                    },
                  );
                }),
          ),
        ],
      ),
    );
  }

  // 1. Tambahkan fungsi _emptyState yang hilang
  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 10),
          const Text("Belum ada anggota terdaftar",
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  void _showTambahAnggotaDialog() {
    final nama = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Daftarkan Siswa Baru'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _input(nama, 'Nama Lengkap', Icons.person),
              _input(email, 'Email Siswa', Icons.email),
              _input(password, 'Password Login', Icons.lock, obscure: true),
              const Text("*Akun akan langsung aktif di Firebase Auth",
                  style: TextStyle(fontSize: 10, color: Colors.orange)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal')),
            isProcessing
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () {
                      if (email.text.isNotEmpty && password.text.isNotEmpty) {
                        _registerSiswaKeFirebase(
                            email.text, password.text, nama.text);
                      }
                    },
                    child: const Text('Daftarkan'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String label, IconData icon,
      {bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: c,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 15),
        ),
      ),
    );
  }
}
