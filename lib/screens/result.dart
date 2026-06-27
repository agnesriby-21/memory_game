import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import '../main.dart';
import 'game.dart';
import 'highscore.dart';
import 'mainmenu.dart';

class ResultPage extends StatefulWidget {
  // jumlah jawaba benar
  final int correctCount;
  // jumalh soal yang dijawab
  final int totalQuestions;
  // skor akhir
  final int score;

  // ini konstrukstor, saat halaman hasil dibuat, harus kasih data jumlah jawaban benar, jumlah soal, dan skor akhir supaya bisa ditampilkan di halaman hasil
  const ResultPage({
    super.key,
    required this.correctCount,
    required this.totalQuestions,
    required this.score,
  });

  @override
  State<ResultPage> createState() {
    return _ResultPageState();
  }
}

class _ResultPageState extends State<ResultPage> {
  @override
  void initState() {
    // saat halaman dibuka langsung simpan data skor
    super.initState();
    saveHighScore();
  }


  Future<void> saveHighScore() async {
    // ambil akses ke shared preferences 
    final prefs = await SharedPreferences.getInstance();
    // ambil data highscore yang berupa list string, kalo gak ada kasih default empty list
    List<String> scores = prefs.getStringList("high_scores") ?? [];
    // tambah skor baru ke list highscore dengan format "username|score", nanti kita bisa split pake "|" untuk ambil username dan score nya
    scores.add("$active_user|${widget.score}");
    scores.sort((a, b) {
      // misal "riby/120" split jadi ["riby", "120"], kita ambil bagian score nya yang di index 1 terus ubah ke int untuk dibandingkan
      int scoreA = int.parse(a.split("|")[1]);
      int scoreB = int.parse(b.split("|")[1]);
      return scoreB.compareTo(scoreA);
    });
    // ambil hanya 3 skor tertinggi untuk disimpan di highscore
    if (scores.length > 3) {
      scores = scores.sublist(0, 3);
    }
    // simpan ke storage
    await prefs.setStringList("high_scores", scores);
  }

  // menentukan gelar berdasarkan jumlah jawaban benar, 10 benar dapat gelar tertinggi, 0 benar dapat gelar terendah
  String getTitle() {
    if (widget.correctCount == 10) return "Maestro dell'Indovinello";
    if (widget.correctCount >= 8) return "Esperto dell'Indovinello";
    if (widget.correctCount >= 6) return "Abile Indovinatore";
    if (widget.correctCount >= 4) return "Principiante dell'Indovinello";
    if (widget.correctCount >= 1) return "Neofita dell'Indovinello";
    return "Sfortunato Indovinatore";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5F0A87), Color(0xFFA4508B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 15,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.stars_rounded,
                    size: 60,
                    color: Colors.orangeAccent,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "RESULT",
                    style: GoogleFonts.bangers(
                      fontSize: 32,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildStatRow("SCORE", "${widget.score}", Colors.deepPurple),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(thickness: 1),
                  ),
                  _buildStatRow(
                    "CORRECT",
                    "${widget.correctCount}/${widget.totalQuestions}",
                    Colors.blue,
                  ),

                  const SizedBox(height: 25),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Text(
                      getTitle(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.bangers(
                        fontSize: 20,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  _buildButton(context, "PLAY AGAIN", Colors.green, () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const Game()),
                    );
                  }),
                  const SizedBox(height: 10),
                  _buildButton(context, "HIGH SCORES", Colors.blueAccent, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const HighScorePage()),
                    );
                  }),
                  const SizedBox(height: 10),
                  _buildButton(context, "MAIN MENU", Colors.grey.shade600, () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MainMenu()),
                      (r) => false,
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(value, style: GoogleFonts.bangers(fontSize: 24, color: color)),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context,
    String text,
    Color color,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 45, 
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.bangers(fontSize: 18, letterSpacing: 1),
        ),
      ),
    );
  }
}
