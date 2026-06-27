import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import '../main.dart';
import 'mainmenu.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<StatefulWidget> createState() {
    return _LoginState();
  }
}

class _LoginState extends State<Login> {
  String username = "";

  // pakai async karena kita perlu menyimpan data ke SharedPreferences sebelum pindah halaman
  void doLogin() async {
    // validasi kalo username kosong, jangan lanjut tampilkan pesan error
    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Username tidak boleh kosong"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // ambil akses ke sharedprefrences, pakai await karna butuh waktu (async)
    final prefs = await SharedPreferences.getInstance();
    // isi variabel active_user dengan username yang diinput
    active_user = username;
    // simpan username ke sharedprefrences dengan key "user_id" dan value active_user
    await prefs.setString("user_id", active_user);

    // kalo widget udah gak ada di widget tree (misal karena user udah keluar dari halaman login), jangan lanjut ke halaman mainmenu
    // karena async bisa aja user udah keluar dari halaman login sebelum proses simpan username selesai, jadi kita cek dulu apakah widget masih mounted sebelum navigasi ke halaman mainmenu
    if (!mounted) return;

    //pindah halaman ke mainmenu, pakai pushReplacement supaya user gak bisa balik ke halaman login (dihapus dari stack)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainMenu()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: Colors.orange.withOpacity(0.2),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.deepPurple, width: 4),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.deepPurple,
                            offset: Offset(4, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.psychology,
                        size: 80,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 25),

                    Text(
                      "MEMORIMAGE",
                      style: GoogleFonts.bangers(
                        fontSize: 50,
                        letterSpacing: 4,
                        color: Colors.deepPurple,
                        shadows: [
                          const Shadow(
                            color: Colors.orange,
                            offset: Offset(3, 3),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      "Train your brain, beat the clock!",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 40),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.black87, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            offset: Offset(0, 5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: TextField(
                        onChanged: (v) => username = v,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          hintText: "TYPE YOUR NAME",
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            letterSpacing: 1,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 65,
                      child: ElevatedButton(
                        onPressed: doLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(
                              color: Colors.white,
                              width: 3,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "LET'S PLAY!",
                              style: GoogleFonts.bangers(
                                fontSize: 28,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
