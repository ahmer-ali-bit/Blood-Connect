import 'dart:async';
import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/screens/auth/login.dart';
import 'package:blood_connect/screens/main%20wrapper/main_wrapper.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // 🔹 Smooth Fade-in Animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();

    // 🔹 Auto Navigate after 3 seconds
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    final bool isLoggedIn = user != null;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => isLoggedIn ? const MainWrapperScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: SizedBox(
            height: height,
            width: width,
            child: Stack(
          children: [
            // -------------------------------------------------------------
            // 1️⃣ CENTER CONTENT (Logo, App Name, Subtitle)
            // -------------------------------------------------------------
            FadeTransition(
              opacity: _fadeAnimation,
              child: Align(
                alignment: const Alignment(0, -0.15),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.08),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 🩸 Blood Drop Logo Image
                      SizedBox(
                        height: height * 0.16,
                        width: width * 0.35,
                        child: Image.asset(
                          'assets/images/blood drop.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.water_drop_rounded,
                            size: width * 0.2,
                            color: AppColors.primaryRed,
                          ),
                        ),
                      ),

                      SizedBox(height: height * 0.025),

                      // 🅰️ Title: BloodConnect ("Blood" Red, "Connect" Black)
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: width * 0.075,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                          children: const [
                            TextSpan(
                              text: 'Blood',
                              style: TextStyle(color: AppColors.primaryRed),
                            ),
                            TextSpan(
                              text: 'Connect',
                              style: TextStyle(color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: height * 0.012),

                      // 📝 Tagline Subtitle
                      Text(
                        'Be a donor. Be someone’s hope.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: width * 0.035,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // -------------------------------------------------------------
            // 2️⃣ BOTTOM RED WAVE GRAPHIC (splash.png)
            // -------------------------------------------------------------
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                width: width,
                height: height * 0.28,
                child: Image.asset(
                  'assets/images/splash.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    // Fallback Clipper Curve
                    return ClipPath(
                      clipper: _BottomWaveClipper(),
                      child: Container(color: AppColors.primaryRed),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }
}

// =====================================================
// 🎨 Fallback Custom Wave Clipper (Fixed)
// =====================================================
class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.moveTo(0, size.height * 0.35);

    var firstControlPoint = Offset(size.width * 0.5, 0);
    var firstEndPoint = Offset(size.width, size.height * 0.35);

    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy, // 👈 Fixed
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
