import 'package:flutter/material.dart';
import 'dart:async';
import 'result.dart';
import '../models/game_image.dart';
import '../data/game_data.dart';
import 'package:percent_indicator/circular_percent_indicator.dart'; 
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

class Game extends StatefulWidget {
  const Game({super.key});

  @override
  State<Game> createState() {
    return _GameState();
  }
}

class _GameState extends State<Game> {
  // fase hafalan
  int currentMemoryIndex = 0;

  // fase pertanyaan
  int currentQuestionIndex = 0;

  // timer untuk menampilkan gambar 3 detik
  late Timer memoryTimer;

  // timer untuk menjawab pertanyaan 30 detik
  late Timer questionTimer;
  int timeLeft = 30;

  // lagi hafalan atau lagi ngerjain soal
  bool isMemoryPhase = true;

  // lagi tampil benar atau salah
  bool showAnswerFeedback = false;

  //skor
  int correctCount = 0;
  int totalScore = 0;

  // soal yang dipilih
  List<GameImage> selectedQuestions = [];

  // pilihan jawaban
  List<GameImage> currentOptions = [];

  // jawaban yang dipilih user
  GameImage? selectedOption;
  
  // audio player untuk efek suara
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    // saat game mulai, generate soal dan masuk fase hafalan
    generateQuestions();
    startMemoryPhase();
  }

  void _playFeedbackSound(bool isCorrect) async {
    String soundPath = isCorrect ? 'sounds/correct.mp3' : 'sounds/incorrect.mp3';
    await _audioPlayer.play(AssetSource(soundPath));
  }

  // untuk generate soal yang ditampilkan
  void generateQuestions() {
    // bikin wadah untuk kelompokkan gambar berdasarankan key nama objek dan value list gambar
    Map<String, List<GameImage>> groupedImages = {};
    // kelompokkan gambar, loop semua gambar
    for (var image in allImages) {
      // cek apakah objek sudah ada di map, kalo belum buat list baru untuk objek itu
      if (!groupedImages.containsKey(image.objectName)) {
        groupedImages[image.objectName] = [];
      }
      // tambahahkan gambar ke list yang sesuai dengan nama objeknya
      groupedImages[image.objectName]!.add(image);
    }

    // ambil satu gambar aja per objek
    List<GameImage> questions = [];
    groupedImages.forEach((objectName, images) {
      images.shuffle();
      questions.add(images.first);
    });
    //urutan soal random
    questions.shuffle();
    // ambil 10 pertama untuk dijadikan soal dari hasil shuffle
    selectedQuestions = questions.take(10).toList();
  }

  // untuk mulai fase hafalan, 
  void startMemoryPhase() {
    //tampilkan gambar tiap 3 detik
    memoryTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      setState(() {
        // pindah ke gambar berikutnya kalo masih ada gambar yang belum ditampilkan, kalo udah semua masuk ke fase pertanyaan
        if (currentMemoryIndex < selectedQuestions.length - 1) {
          currentMemoryIndex++;
        } else {
          // stop timer hafalan
          memoryTimer.cancel();
          // selesai fase hafalan, masuk ke fase pertanyaan
          isMemoryPhase = false;
          // reset index soal untuk mulai dari soal pertama
          currentQuestionIndex = 0;
          // buat pilihan jawaban
          generateOptions();
          // mulai countdown untuk menjawab soal 30 dtk
          startQuestionTimer();
        }
      });
    });
  }

  // daftar pilihan jawaban untuk soal sekarang 
  void generateOptions() {
    // ammbil jawaban benar untuk soal sekarang
    GameImage correctAnswer = selectedQuestions[currentQuestionIndex];
    // cari semua gambar yang punya nama objek sama dengan jawaban benar, 
    List<GameImage> sameObjectImages = allImages.where((img) {
      return img.objectName == correctAnswer.objectName;
    }).toList();
    // salin list hasil filter ke currentOptions
    currentOptions = List.from(sameObjectImages);
    // acak urutannya supaya jawaban benar gak selalu di posisi yang sama
    currentOptions.shuffle();
  }

  // dipanggil saat user milih jawaban 
  void checkAnswer(GameImage selectedImage) {
    //kalo lagi nampilin bener/salah, abaikan klik lain supaya gak double input
    if (showAnswerFeedback) return;
    // stop timer soal karena user udah milih jawaban
    questionTimer.cancel();
    // bandingkan opsi yang dipilih dengan jawaban benar (berdasarkan imagePath).
    bool isCorrect = selectedImage.imagePath == selectedQuestions[currentQuestionIndex].imagePath;

    // play sound feedback benar/salah
    _playFeedbackSound(isCorrect);

    // update ui dan skor
    setState(() {
      // tandai opsi yang di pilih supaya bisa ditandai di ui
      selectedOption = selectedImage;
      // tampilkan border hijau/merah untuk feedback benar/salah
      showAnswerFeedback = true;
      // kalo jawaban benar
      if (isCorrect) {
        // tambah jumlah jawaban benar
        correctCount++;
        // tambah skor berdasarkan sisa waktu
        totalScore += timeLeft;
      }
    });

    // tundak 1 detik untuk kasih waktu user liat feedback benar/salah sebelum lanjut ke soal berikutnya
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        //reset untuk soal berikutnya
        showAnswerFeedback = false;
        selectedOption = null;
        // panggil ini untuk lanjut ke soal berikutnya
        nextQuestion();
      });
    });
  }

  // countdown untuk menjawab soal
  void startQuestionTimer() {
    // tiap soal mulai dari 30 detik
    timeLeft = 30; 
    // tiap 1 detik code ini jalan untuk update timer dan cek apakah waktu habis
    questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        // kalo waktu habis, stop timer dan lanjut ke soal berikutnya
        if (timeLeft == 0) {
          timer.cancel();
          nextQuestion();
        } else {
          // kalo masih ada waktu kurangi 1 detik
          timeLeft--;
        }
      });
    });
  }

  // pindah ke soal berikutnya
  void nextQuestion() {
    // kalo belum soal terakhir, masih bisa lanjut
    if (currentQuestionIndex < selectedQuestions.length - 1) {
      // pindah ke soal berikutnya
      currentQuestionIndex++;
      // generate pilihan jawaban 
      generateOptions();
      // mulai timer untuk soal berikutnya
      startQuestionTimer();
    } else {
      // kalo udah soal terakhir, masuk ke halaman hasil
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultPage(
            correctCount: correctCount,
            totalQuestions: selectedQuestions.length,
            score: totalScore,
          ),
        ),
      );
    }
  }

  @override
  // panggil saat halaman ditutup untuk bersihin resource, stop timer, dan stop audio player supaya gak jalan terus di background
  void dispose() {
    if (isMemoryPhase) memoryTimer.cancel();
    if (!isMemoryPhase) questionTimer.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBigBadge(Icons.stars, "$totalScore", Colors.orange),
                    _buildBigBadge(Icons.grid_view, "${currentQuestionIndex + 1}/10", Colors.cyanAccent),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: const [
                        BoxShadow(blurRadius: 25, color: Colors.black45, offset: Offset(0, 12)),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isMemoryPhase) ...[
                          Text(
                            "MEMORIZE!",
                            style: GoogleFonts.bangers(fontSize: 36, color: Colors.deepPurple, letterSpacing: 2),
                          ),
                          const SizedBox(height: 30),
                          Container(
                            height: 220,
                            width: 220,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: Colors.deepPurple.shade100, width: 4),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Image.asset(
                                selectedQuestions[currentMemoryIndex].imagePath,
                                key: ValueKey(currentMemoryIndex),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: LinearProgressIndicator(
                              value: (currentMemoryIndex + 1) / 10,
                              minHeight: 14,
                              backgroundColor: Colors.grey.shade200,
                              color: Colors.orangeAccent,
                            ),
                          ),
                        ] else ...[
                          Text(
                            "WHICH ONE?",
                            style: GoogleFonts.bangers(fontSize: 36, color: Colors.deepPurple, letterSpacing: 2),
                          ),
                          const SizedBox(height: 20),
                          CircularPercentIndicator(
                            radius: 55,
                            lineWidth: 8,
                            percent: timeLeft / 30,
                            center: Text(
                              "$timeLeft",
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            progressColor: timeLeft > 10 ? Colors.green : Colors.red,
                            backgroundColor: Colors.grey.shade200,
                            circularStrokeCap: CircularStrokeCap.round,
                            animation: true,
                            animateFromLastPercent: true,
                          ),
                          const SizedBox(height: 30),
                          Wrap(
                            spacing: 15,
                            runSpacing: 15,
                            alignment: WrapAlignment.center,
                            children: currentOptions.map((item) {
                              bool isSelected = selectedOption == item;
                              bool isCorrect = item.imagePath == selectedQuestions[currentQuestionIndex].imagePath;
                              
                              return GestureDetector(
                                onTap: () => checkAnswer(item),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 125, // Card diperbesar
                                  height: 125, // Card diperbesar
                                  padding: const EdgeInsets.all(15),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(25),
                                    border: Border.all(
                                      width: 6,
                                      color: showAnswerFeedback && isSelected
                                          ? (isCorrect ? Colors.green : Colors.red)
                                          : Colors.grey.shade100,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
                                    ],
                                  ),
                                  child: Image.asset(item.imagePath),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBigBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.bangers(color: Colors.white, fontSize: 24, letterSpacing: 1),
          ),
        ],
      ),
    );
  }
}