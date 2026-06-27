import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

import '../main.dart';
import 'game.dart';
import 'highscore.dart';
import 'login.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<StatefulWidget> createState() {
    return _MainMenuState();
  }
}

class _MainMenuState extends State<MainMenu>
    // untuk kontrol animasi
    with SingleTickerProviderStateMixin {
  // untuk animasi tombol play yg pas ditekan mengecil lalu membesar lagi
  double scale = 1.0;
  // putar suara
  final AudioPlayer _audioPlayer = AudioPlayer();

  // ambil file suara dari assets lalu di mainkan saat di tekan
  //pakai async karena butuh waktu untuk load file suara
  void _playClickSound() async {
    await _audioPlayer.play(AssetSource('sounds/klikplay.mp3'));
  }

  @override
  //bersihin resource audio player saat widget dihapus dari widget tree (misal saat logout atau keluar dari aplikasi)
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void doLogout() async {
    // ambil data sharedprefrences 
    final prefs = await SharedPreferences.getInstance();
    // lalu hapus data user_id untuk logout
    await prefs.remove("user_id");
    //kosongkan user active
    active_user = "";

    //pastikan widget aktif saat navigasi
    if (!mounted) return;

    //pindah ke halaman login dan hapus semua halaman sebelumnya dari stack 
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
      (route) => false,
    );
  }

  Drawer myDrawer() {
    return Drawer(
      child: Column(
        children: <Widget>[
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple, Color(0xFF5F0A87)],
              ),
            ),
            accountName: Text(
              active_user == "" ? "Guest" : active_user,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: const Text("Player Profile"),
            currentAccountPicture: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.deepPurple, size: 40),
              ),
            ),
          ),
          ListTile(
            title: const Text(
              "High Score",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            leading: const Icon(Icons.emoji_events, color: Colors.orange),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HighScorePage()),
              );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            leading: const Icon(Icons.logout, color: Colors.red),
            onTap: doLogout,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      drawer: myDrawer(),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5F0A87), Color(0xFFA4508B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.videogame_asset,
                size: 80,
                color: Colors.yellow,
              ),
            ),
            const SizedBox(height: 20),

            Text(
              "MEMORIMAGE",
              style: GoogleFonts.bangers(
                fontSize: 60,
                color: Colors.white,
                letterSpacing: 4,
                shadows: [
                  const Shadow(
                    color: Colors.black45,
                    offset: Offset(4, 4),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  "Remember the images, then pick the correct one before time runs out!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 50),

            GestureDetector(
              onTapDown: (_) => setState(() => scale = 0.9),
              onTapUp: (_) {
                setState(() => scale = 1.0);
                _playClickSound();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Game()),
                );
              },
              onTapCancel: () => setState(() => scale = 1.0),
              child: AnimatedScale(
                scale: scale,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  width: 250,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: Colors.black87, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        offset: Offset(0, 8),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.play_arrow,
                        size: 35,
                        color: Colors.black,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "PLAY GAME",
                        style: GoogleFonts.bangers(
                          fontSize: 32,
                          color: Colors.black,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 60),

            const Text(
              "Icons Games by flaticon.com • Sounds by pixabay.com",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white60,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
