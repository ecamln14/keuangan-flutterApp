import 'package:flutter/material.dart';
// Welcome Screen - Main app placeholder
class WelcomeScreen extends StatefulWidget {
  final String nextRoute; // Store the nextRoute parameter

  const WelcomeScreen({super.key, required this.nextRoute});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    // Optional: Show welcome message
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Welcome to DompetQ! Siap Untuk Mengatur Keuanganmu.'),
            backgroundColor: Color(0xFFBB00E5),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'DompetQ',
          style: TextStyle(
            color: Color(0xFFBB00E5),
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Welcome illustration
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.purple[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet,
                size: 60,
                color: Colors.purple[600],
              ),
            ),

            const SizedBox(height: 30),

            // Welcome text
            const Text(
              'Welcome to DompetQ!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1D1517),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Siap Untuk Atur\nKeuangamu?',
              style: TextStyle(
                fontSize: 17,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 40),

            // Get Started button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ElevatedButton(
                onPressed: () {
                  // Use the nextRoute parameter for navigation
                  Navigator.pushReplacementNamed(context, widget.nextRoute);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7F1994),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Get Started',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}