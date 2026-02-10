import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/login_pages.dart';
import 'pages/home_pages.dart';
import 'pages/book_list_pages.dart';
import 'pages/profile_page.dart';
import 'models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Firebase sesuai platform (Web/Windows/Mobile)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Perpus App',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xffF6F8FF),
        primaryColor: Colors.blue,
        fontFamily: 'Poppins',
      ),
      home: const LoginPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  final User user;
  const MainPage({super.key, required this.user});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;
  late final List<Widget> pages;
  late final List<BottomNavigationBarItem> navItems;

  @override
  void initState() {
    super.initState();
    // Inisialisasi halaman berdasarkan role user
    pages = [
      const HomePage(),
      const BookListPage(),
      ProfilePage(user: widget.user),
    ];

    navItems = widget.user.role == 'admin' 
      ? const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Kelola'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ]
      : const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Buku'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: navItems,
      ),
    );
  }
}