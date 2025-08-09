import 'package:flutter/material.dart';

// Loading Screen - bisa digunakan untuk loading pertama dan kedua
class LoadingScreen extends StatefulWidget {
  final String nextRoute;
  final String loadingText;

  const LoadingScreen({
    super.key,
    required this.nextRoute,
    this.loadingText = 'Loading...', // default value
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    // Auto navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        // Navigasi berdasarkan nextRoute
        switch (widget.nextRoute) {
          case '/splash1':
            Navigator.pushReplacementNamed(context, '/splash1');
            break;
          case '/welcome':
            Navigator.pushReplacementNamed(context, '/welcome');
            break;
          default:
            Navigator.pushReplacementNamed(context, widget.nextRoute);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Loading indicator with logo background
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3077E2)),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              widget.loadingText,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ),
    );
  }
}