// import 'package:flutter/material.dart';
// import 'package:animate_do/animate_do.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:line_icons/line_icons.dart';

// class AdminLoginPage extends StatefulWidget {
//   const AdminLoginPage({super.key});

//   @override
//   State<AdminLoginPage> createState() => _AdminLoginPageState();
// }

// class _AdminLoginPageState extends State<AdminLoginPage> {
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final formKey = GlobalKey<FormState>();
//     bool _isObscured = true;
//     final bool _isLoading = false;

//   @override
//   void dispose() {
//     emailController.dispose();
//     passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             colors: [Colors.red.shade900, Colors.red.shade800, Colors.red.shade400],
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: <Widget>[
//             SizedBox(height: 80),
//             Padding(
//               padding: EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: <Widget>[
//                   FadeInUp(
//                     duration: Duration(milliseconds: 1000),
//                     child: Text(
//                       "Login Admin",
//                       style: GoogleFonts.poppins(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                   SizedBox(height: 10),
//                   FadeInUp(
//                     duration: Duration(milliseconds: 1300),
//                     child: Text(
//                       "Masuk ke akun administrator",
//                       style: GoogleFonts.poppins(color: Colors.white, fontSize: 18),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 20),
//             Expanded(
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.only(
//                     topLeft: Radius.circular(60),
//                     topRight: Radius.circular(60),
//                   ),
//                 ),
//                 child: Padding(
//                   padding: EdgeInsets.all(30),
//                   child: ListView(
//                     children: <Widget>[
//                       SizedBox(height: 60),
//                       FadeInUp(
//                         duration: Duration(milliseconds: 1400),
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(10),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Color.fromRGBO(0, 0, 0, .3),
//                                 blurRadius: 20,
//                                 offset: Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             children: <Widget>[
//                               Container(
//                                 padding: EdgeInsets.all(10),
//                                 decoration: BoxDecoration(
//                                   border: Border(
//                                     bottom: BorderSide(
//                                       color: Colors.grey.shade200,
//                                     ),
//                                   ),
//                                 ),
//                                 child: TextField(
//                                   controller: emailController,
//                                   decoration: InputDecoration(
//                                     hintText: "Username atau Email",
//                                     hintStyle: GoogleFonts.poppins(color: Colors.grey),
//                                     border: InputBorder.none,
//                                     prefixIcon: Icon(LineIcons.user, color: Colors.red.shade900),
//                                   ),
//                                 ),
//                               ),
//                               Container(
//                                 padding: EdgeInsets.all(10),
//                                 child: TextField(
//                                   controller: passwordController,
                                  
//                                   obscureText: _isObscured,
//                                   decoration: InputDecoration(
//                                     hintText: "Password",
//                                     hintStyle:
//                                         GoogleFonts.poppins(color: Colors.grey),
//                                     border: InputBorder.none,
//                                     prefixIcon: Icon(LineIcons.lock,
//                                         color: Colors.red.shade900),

                                    
//                                     suffixIcon: IconButton(
//                                       icon: Icon(
//                                         _isObscured
//                                             ? LineIcons.eyeSlash
//                                             : LineIcons.eye,
//                                         color: Colors.grey,
//                                       ),
//                                       onPressed: () {
//                                         setState(() {
//                                           _isObscured =
//                                               !_isObscured; // Membalikkan nilai true/false
//                                         });
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: 40),
//                       FadeInUp(
//                         duration: Duration(milliseconds: 1500),
//                         child: Align(
//                           alignment: Alignment.centerRight,
//                           child: Text(
//                             "Lupa Password?",
//                             style: GoogleFonts.poppins(color: Colors.grey),
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: 40),
//                       FadeInUp(
//                         duration: Duration(milliseconds: 1600),
//                         child: MaterialButton(
//                           onPressed: _isLoading ? null : () {
//                             if (emailController.text.isEmpty || passwordController.text.isEmpty) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text('Username dan Password harus diisi'),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                             } else {
//                               // loginUserWithEmailAndPassword().then((_) {
//                               // });
//                             }
//                           },
//                           height: 50,
//                           color: Colors.red.shade900,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(50),
//                           ),
//                           child: Center(
//                             child: _isLoading
//                                 ? SizedBox(
//                                     width: 20,
//                                     height: 20,
//                                     child: CircularProgressIndicator(
//                                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                                       strokeWidth: 2,
//                                     ),
//                                   )
//                                 : Text(
//                                     "Login",
//                                     style: GoogleFonts.poppins(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 16,
//                                     ),
//                                   ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: 20),
//                       FadeInUp(
//                         duration: Duration(milliseconds: 1700),
//                         child: GestureDetector(
//                           onTap: () {
//                             // Navigator.push(context,
//                             //     MaterialPageRoute(builder: (context) => AdminDaftarPage()));
//                           },
//                           child: Center(
//                             child: RichText(
//                               text: TextSpan(
//                                 children: [
//                                   TextSpan(
//                                     text: "Belum punya akun? ",
//                                     style: GoogleFonts.poppins(
//                                       color: Colors.grey,
//                                     ),
//                                   ),
//                                   TextSpan(
//                                     text: "Daftar Sekarang",
//                                     style: GoogleFonts.poppins(
//                                       color: Colors.red.shade900,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         )
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }