import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'home_admin.dart';

class KelolaTransaksi extends StatefulWidget {
  const KelolaTransaksi({super.key});

  @override
  State<KelolaTransaksi> createState() => _KelolaTransaksiState();
}

class _KelolaTransaksiState extends State<KelolaTransaksi> {
  TextEditingController searchController = TextEditingController();
  String selectedFilter = 'Semua';
  
  final CollectionReference _transaksiDb = 
      FirebaseFirestore.instance.collection('transaksi');

  // --- FUNGSI GENERATE PDF ---
  Future<void> _generatePdf(List<QueryDocumentSnapshot> docs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text("LAPORAN TRANSAKSI PERPUSTAKAAN ARZY", 
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 5),
          pw.Text("Tanggal Cetak: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}"),
          pw.Divider(),
          pw.SizedBox(height: 15),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
            headers: ['Siswa', 'Buku', 'Pinjam', 'Target', 'Status'],
            data: docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return [
                data['siswa'],
                data['bukuJudul'],
                data['tanggalPinjam'],
                data['tanggalKembaliTarget'],
                data['status'],
              ];
            }).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Perpustakaan_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  // FUNGSI UPDATE STATUS
  void _updateStatus(String docId, String statusSaatIni) async {
    if (statusSaatIni == 'Dikembalikan') return;

    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Tandai buku ini sebagai 'Sudah Dikembalikan'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Ya, Sudah")),
        ],
      ),
    );

    if (confirm == true) {
      await _transaksiDb.doc(docId).update({
        'status': 'Dikembalikan',
        'tanggalKembaliAktual': DateFormat('yyyy-MM-dd').format(DateTime.now()),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Status diperbarui!")));
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _transaksiDb.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Scaffold(body: Center(child: Text("Terjadi Kesalahan")));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final allDocs = snapshot.data!.docs;
        int totalBuku = allDocs.length;
        int dipinjam = allDocs.where((d) => d['status'] == 'Dipinjam').length;
        int dikembalikan = allDocs.where((d) => d['status'] == 'Dikembalikan').length;

        final query = searchController.text.toLowerCase();
        final filteredDocs = allDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          bool matchFilter = selectedFilter == 'Semua' || data['status'] == selectedFilter;
          bool matchSearch = data['siswa'].toString().toLowerCase().contains(query) ||
                             data['bukuJudul'].toString().toLowerCase().contains(query);
          return matchFilter && matchSearch;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kelola Transaksi', style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: Colors.blue[700],
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeAdmin())),
            ),
          ),
          
          // TOMBOL POJOK BAWAH
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _generatePdf(filteredDocs),
            backgroundColor: Colors.blue[800],
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            label: const Text("Cetak Laporan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),

          body: Column(
            children: [
              _buildStatSummary(totalBuku, dipinjam, dikembalikan),
              _buildSearchBar(),
              Expanded(
                child: filteredDocs.isEmpty 
                  ? const Center(child: Text("Data tidak ditemukan")) 
                  : ListView.builder(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 80),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        final doc = filteredDocs[index];
                        final data = doc.data() as Map<String, dynamic>;
                        return _buildTransaksiCard(doc.id, data);
                      },
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildStatSummary(int total, int pinjam, int kembali) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _statItem('Total', total.toString(), Colors.blue),
          const SizedBox(width: 10),
          _statItem('Pinjam', pinjam.toString(), Colors.orange),
          const SizedBox(width: 10),
          _statItem('Kembali', kembali.toString(), Colors.green),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8))),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari siswa/buku...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _buildFilterDropdown(),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[400]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<String>(
        value: selectedFilter,
        underline: const SizedBox(),
        items: ['Semua', 'Dipinjam', 'Dikembalikan'].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
        onChanged: (v) => setState(() => selectedFilter = v!),
      ),
    );
  }

  Widget _buildTransaksiCard(String id, Map<String, dynamic> data) {
    bool isDipinjam = data['status'] == 'Dipinjam';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: InkWell(
        onTap: () => _updateStatus(id, data['status']),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(data['siswa'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  _statusBadge(data['status'], isDipinjam),
                ],
              ),
              const Divider(height: 20),
              _infoRow(Icons.book, "Buku: ${data['bukuJudul']}"),
              _infoRow(Icons.calendar_today, "Pinjam: ${data['tanggalPinjam']}"),
              _infoRow(Icons.event_note, "Target: ${data['tanggalKembaliTarget']}"),
              if (!isDipinjam) 
                _infoRow(Icons.check_circle, "Kembali: ${data['tanggalKembaliAktual']}", color: Colors.green),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String label, bool isDipinjam) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDipinjam ? Colors.orange[50] : Colors.green[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(color: isDipinjam ? Colors.orange[800] : Colors.green[800], fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color ?? Colors.grey[600]),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 13, color: color ?? Colors.grey[700])),
        ],
      ),
    );
  }
}