import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class HighScorePage extends StatefulWidget {
  const HighScorePage({super.key});

  @override
  State<HighScorePage> createState() {
    return _HighScorePageState();
  }
}

class _HighScorePageState extends State<HighScorePage> {
  List<String> highScores = [];

  @override
  //dijalankan sekali saat halaman pertama kali dibuat, panggil fungsi loadHighScores untuk ambil data highscore dari sharedprefrences
  void initState() {
    super.initState();
    loadHighScores();
  }

  //function untuk ambil data score 
  Future<void> loadHighScores() async {
    //ambil akses ke sharedprefrences 
    final prefs = await SharedPreferences.getInstance();
    // panggil setState supaya ui terupdate dengan data highscore terbaru
    setState(() {
      // ambil data dgn key "high_scores" yang berupa list string, kalo gak ada kasih default empty list
      highScores = prefs.getStringList("high_scores") ?? [];
    });
  }

  // tentukan warna medali berdasarkan peringkat, 1 emas, 2 perak, 3 perunggu
  Color getRankColor(int index) {
    if (index == 0) return const Color(0xFFFFD700);
    if (index == 1) return const Color(0xFFC0C0C0);
    return const Color(0xFFCD7F32);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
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
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Icon(Icons.emoji_events, size: 80, color: Colors.yellow),
              const SizedBox(height: 10),
              Text(
                "TOP 3 SCORES",
                style: GoogleFonts.bangers(
                  fontSize: 36,
                  color: Colors.white,
                  letterSpacing: 2,
                  shadows: [
                    const Shadow(color: Colors.black45, offset: Offset(2, 2)),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: highScores.isEmpty
                      ? Center(
                          child: Text(
                            "No scores yet!",
                            style: GoogleFonts.bangers(
                              fontSize: 24,
                              color: Colors.white70,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: highScores.length,
                          itemBuilder: (context, index) {
                            List<String> split = highScores[index].split("|");
                            String name = split[0];
                            String score = split[1];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 15),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 10,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: getRankColor(index),
                                    child: Text(
                                      "${index + 1}",
                                      style: GoogleFonts.bangers(
                                        fontSize: 22,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.deepPurple,
                                          ),
                                        ),
                                        Text(
                                          "SCORE: $score",
                                          style: GoogleFonts.bangers(
                                            fontSize: 20,
                                            color: Colors.grey.shade700,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.military_tech,
                                    color: Colors.deepPurpleAccent,
                                    size: 24,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
