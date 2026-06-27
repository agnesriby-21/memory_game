import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/login.dart';
import 'screens/mainmenu.dart';

String active_user = "";

Future<void> main() async {
  //pastikan flutter udah siap sblm akses data async
  WidgetsFlutterBinding.ensureInitialized();

  // ambil akses ke penyimpanan lokal (sharedprefrences)
  final prefs = await SharedPreferences.getInstance();
  // ambil data
  String user_id = prefs.getString("user_id") ?? '';

  // kalo ada user tersimpan di sharedprefrences, jadikan user aktif jadi user tetap login sampai dia logout
  if (user_id != '') {
    active_user = user_id;
  }

  runApp(MyApp(isLoggedIn: user_id != ''));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memorimage',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: isLoggedIn ? const MainMenu() : const Login(),
    );
  }
}