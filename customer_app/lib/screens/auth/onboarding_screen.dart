import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'login_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const purple = Color(0xFF896AFB);
  static const deepPurple = Color(0xFF6F45F5);
  static const darkText = Color(0xFF181820);
  static const background = Color(0xFFF8F6FF);

  void _continue(BuildContext context) {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Soft purple background shape.
            Positioned(
              top: -170,
              right: -150,
              child: Container(
                width: 390,
                height: 390,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6DCFF),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Bottom lavender accent.
            Positioned(
              right: -100,
              bottom: 100,
              child: Container(
                width: 260,
                height: 260,
                decoration: const BoxDecoration(
                  color: Color(0xFFF0EBFF),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Header.
            Positioned(
              top: 10,
              left: 22,
              right: 22,
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.home_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Jivami',
                    style: GoogleFonts.urbanist(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: darkText,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _continue(context),
                    child: Text(
                      'Skip',
                      style: GoogleFonts.inter(
                        color: deepPurple,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Large property circle.
            Positioned(
              top: 78,
              left: -20,
              child: const _StayCircle(
                size: 178,
                imageUrl: 'https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?auto=format&fit=crop&w=700&q=90',
              ),
            ),

            // City / Lagos-inspired circle.
            Positioned(
              top: 170,
              right: -30,
              child: const _StayCircle(
                size: 125,
                imageUrl: 'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?auto=format&fit=crop&w=600&q=90',
              ),
            ),

            // Resort circle.
            Positioned(
              top: 335,
              left: -35,
              child: const _StayCircle(
                size: 118,
                imageUrl: 'https://images.unsplash.com/photo-1600607688969-a5bfcd646154?auto=format&fit=crop&w=600&q=90',
              ),
            ),

            // Woman.
            Positioned(
              top: 82,
              left: 45,
              right: 20,
              height: size.height * 0.59,
              child: Image.asset(
                'assets/images/onboarding_woman.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
              ),
            ),

            // Curved white content area.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: size.height * 0.43,
              child: ClipPath(
                clipper: _OnboardingPanelClipper(),
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(28, 60, 28, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: purple,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      const SizedBox(height: 15),

                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.urbanist(
                            fontSize: 35,
                            height: 1.02,
                            fontWeight: FontWeight.w800,
                            color: darkText,
                          ),
                          children: const [
                            TextSpan(text: 'Find your\n'),
                            TextSpan(
                              text: 'perfect stay',
                              style: TextStyle(color: deepPurple),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        'Discover beautiful homes across Nigeria '
                        'for weekend getaways, work trips, and longer stays.',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 1.5,
                          color: Colors.black54,
                        ),
                      ),

                      const Spacer(),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          _PageIndicator(active: true),
                          SizedBox(width: 7),
                          _PageIndicator(active: false),
                          SizedBox(width: 7),
                          _PageIndicator(active: false),
                        ],
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: FilledButton(
                          onPressed: () => _continue(context),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            backgroundColor: purple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 42),

                              Expanded(
                                child: Center(
                                  child: Text(
                                    'Start Exploring',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),

                              Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: deepPurple,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _StayCircle extends StatelessWidget {
  final double size;
  final String imageUrl;

  const _StayCircle({required this.size, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) {
            return Container(
              color: const Color(0xFFF3F0FF),
              alignment: Alignment.center,
              child: const Icon(
                Icons.home_work_outlined,
                color: Color(0xFF896AFB),
                size: 30,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  final bool active;

  const _PageIndicator({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: active ? 22 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF896AFB) : const Color(0xFFE1E1E8),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

class _OnboardingPanelClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 45);

    path.quadraticBezierTo(size.width * 0.22, 8, size.width * 0.48, 18);

    path.quadraticBezierTo(size.width * 0.72, 27, size.width, 0);

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
