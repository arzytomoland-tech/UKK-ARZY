import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';
import 'home_admin.dart';
import '../main.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String role = 'siswa';
  bool obscure = true;
  bool isLoading = false;

  // --- LOGIKA LOGIN (Sesuai kode awal Anda) ---
  void login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);
      if (role == 'admin') {
        await _prosesLoginAdmin();
      } else {
        await _prosesLoginSiswa();
      }
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _prosesLoginAdmin() async {
    try {
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (userCredential.user!.email!.endsWith('@admin.com')) {
        await _saveSession('admin');
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeAdmin()));
      } else {
        await FirebaseAuth.instance.signOut();
        _showErrorSnackBar("Akses Ditolak!");
      }
    } catch (e) { _showErrorSnackBar(e.toString()); }
  }

  Future<void> _prosesLoginSiswa() async {
     try {
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      String uid = userCredential.user?.uid ?? "";
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      
      if (!userDoc.exists) {
        await FirebaseAuth.instance.signOut();
        _showErrorSnackBar("Akun tidak terdaftar.");
        return;
      }

      await _saveSession('siswa');
      final userData = userDoc.data() as Map<String, dynamic>;
      final userSiswa = User(
        nomorAnggota: uid,
        nama: (userData['nama'] ?? "SISWA").toString().toUpperCase(),
        email: emailController.text,
        password: '',
        role: 'siswa',
      );

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainPage(user: userSiswa)));
    } catch (e) { _showErrorSnackBar(e.toString()); }
  }

  Future<void> _saveSession(String r) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isLogin', true);
    await p.setString('role', r);
  }

  void _showErrorSnackBar(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: Colors.redAccent));
  }

  // --- UI DESIGN MODERN KONTRAS ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          _buildBlurLight(const Color(0xFF3B82F6).withOpacity(0.2), -100, -50),
          _buildBlurLight(const Color(0xFF8B5CF6).withOpacity(0.1), null, -100, bottom: -150, right: -50),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 40),
                    _buildGlassCard(),
                    const SizedBox(height: 30),
                    const Text("© 2026 Arzy Perpustakaan BROOO", style: TextStyle(color: Colors.white24, fontSize: 10)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlurLight(Color color, double? top, double? left, {double? bottom, double? right}) {
    return Positioned(
      top: top, left: left, bottom: bottom, right: right,
      child: Container(
        height: 300, width: 300,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 100, sigmaY: 100), child: Container(color: Colors.transparent)),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.1), shape: BoxShape.circle, border: Border.all(color: Colors.blueAccent.withOpacity(0.5))),
          child: const Icon(Icons.auto_stories_rounded, size: 45, color: Colors.blueAccent),
        ),
        const SizedBox(height: 20),
        const Text("Arzy Perpustakaan", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 5)),
        const Text("Membaca Pintu Dunia, kata Jokowi", style: TextStyle(color: Colors.blueAccent, fontSize: 12)),
      ],
    );
  }

  Widget _buildGlassCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(35),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(35),
            border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildModernToggle(),
                const SizedBox(height: 35),
                _buildTextField(emailController, "Email Address", Icons.alternate_email_rounded),
                const SizedBox(height: 20),
                _buildTextField(passwordController, "Password", Icons.lock_outline_rounded, isPassword: true),
                const SizedBox(height: 40),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernToggle() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          _toggleItem('siswa', "SISWA"),
          _toggleItem('admin', "ADMIN"),
        ],
      ),
    );
  }

  Widget _toggleItem(String target, String label) {
    bool active = role == target;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => role = target),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: active ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(15)),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: active ? Colors.black : Colors.white54, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, {bool isPassword = false}) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPassword ? obscure : false,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label, labelStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.blueAccent, size: 18),
        suffixIcon: isPassword ? IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: Colors.white38), onPressed: () => setState(() => obscure = !obscure)) : null,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blueAccent)),
        filled: true, fillColor: Colors.white.withOpacity(0.03),
      ),
      validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity, height: 55,
      child: ElevatedButton(
        onPressed: isLoading ? null : login,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        child: isLoading ? const CircularProgressIndicator(color: Colors.black) : const Text("MASUK", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
      ),
    );
  }
}