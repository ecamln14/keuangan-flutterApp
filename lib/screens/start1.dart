import 'package:flutter/material.dart';
import 'dart:async';

class Start1Screen extends StatefulWidget {
  const Start1Screen({super.key});

  @override
  State<Start1Screen> createState() => _Start1ScreenState();
}

class _Start1ScreenState extends State<Start1Screen> {
  @override
  void initState() {
    super.initState();

    // Tambahkan log biar bisa dilacak di console
    Timer(const Duration(seconds: 5), () {
      // ignore: avoid_print
      print("✅ Timer selesai, mau pindah ke /start...");
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/start');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDA79FA),
      body: SafeArea(
        child: Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  // ignore: deprecated_member_use
                  // ignore: deprecated_member_use
                  // ignore: deprecated_member_use
                  color: const Color(0xFF000000).withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 10,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Efek glow
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        // ignore: deprecated_member_use
                        Colors.blueAccent.withOpacity(0.3),
                        Colors.transparent,
                      ],
                      stops: const [0.1, 0.9],
                    ),
                  ),
                ),
                // Gambar utama / fallback icon
                Image.asset(
                  "assets/images/hin.png",
                  width: 100,
                  height: 100,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint("Gagal load image: $error");
                    return const Icon(
                      Icons.money,
                      size: 50,
                      color: Color(0xFFD1C4E9), // Ungu muda
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
