class BorrowedBook {
  final String title;
  final DateTime borrowDate;
  final DateTime returnDate;

  BorrowedBook({
    required this.title,
    required this.borrowDate,
    required this.returnDate,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'borrowDate': borrowDate.toIso8601String(),
        'returnDate': returnDate.toIso8601String(),
      };

  factory BorrowedBook.fromJson(Map<String, dynamic> json) {
    return BorrowedBook(
      title: json['title'],
      borrowDate: DateTime.parse(json['borrowDate']),
      returnDate: DateTime.parse(json['returnDate']),
    );
  }
}

// Model untuk User
class User {
  final String nomorAnggota;
  final String nama;
  String email; // Dapat diubah
  String password; // Dapat diubah
  final String role; // 'admin' atau 'siswa'
  final String? noTelepon;
  final String? kelas;
  final String? nis;

  User({
    required this.nomorAnggota,
    required this.nama,
    required this.email,
    required this.password,
    required this.role,
    this.noTelepon,
    this.kelas,
    this.nis,
    
  });
}

// Data dummy users - bisa diakses dari semua halaman
List<User> dummyUsers = [
  User(
    nomorAnggota: '0001',
    nama: 'Admin',
    email: 'admin@gmail.com',
    password: '12345',
    role: 'admin',
    noTelepon: '08123456789',
    kelas: '-',
    nis: '-',
  ),

];
