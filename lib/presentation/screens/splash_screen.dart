import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacementNamed(context, '/login');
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
            Image.asset(
              'assets/images/logo.png',
              width: 180,
              height: 180,
            )
            .animate(onPlay: (controller) => controller.repeat(reverse: true))
            .scale(
              duration: const Duration(seconds: 2),
              begin: const Offset(1.0, 1.0),
              end: const Offset(1.05, 1.05),
              curve: Curves.easeInOut,
            )
            .fadeIn(duration: const Duration(milliseconds: 800)),
            
            const SizedBox(height: 24),
            
            Text(
              'Dentist AI',
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF004D4D),
                letterSpacing: 1.2,
              ),
            )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 400), duration: const Duration(milliseconds: 800))
            .slideY(begin: 0.5, end: 0),
          ],
        ),
      ),
    );
  }
}
