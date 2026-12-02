import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../core/widgets/jivami_logo.dart';
import '../dashboard/dashboard_screen.dart';
import 'register_screen.dart';

class AuthFlowScreen extends StatefulWidget {
  const AuthFlowScreen({super.key});

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  static const purple = Color(0xFF896AFB);
  static const deepPurple = Color(0xFF6F45F5);
  static const darkText = Color(0xFF181820);
  static const background = Color(0xFFF8F6FF);

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showLogin = false;
  bool _loading = false;
  bool _obscurePassword = true;

  void _openLogin() {
    FocusScope.of(context).unfocus();

    setState(() {
      _showLogin = true;
    });
  }

  void _showOnboarding() {
    FocusScope.of(context).unfocus();

    setState(() {
      _showLogin = false;
    });
  }

  Future<void> _login() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email and password.')),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final response = await ApiClient.post('/auth/login', {
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
      });

      final token = response['accessToken'] as String;

      await TokenStorage.saveToken(token);

      await ApiClient.get('/users/me', token: token);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFCFAFF),
              Color(0xFFF0E8FF),
              Color(0xFFDFD1FC),
              Color(0xFFCFBDF8),
            ],
            stops: [0.0, 0.25, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.maxHeight;

              final panelTop = height * 0.55;
              const heroTop = 68.0;

              return Stack(
                children: [
                  // Animated traveler and property images.
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeInOutCubic,
                    top: _showLogin ? -180 : heroTop,
                    left: 0,
                    right: 0,
                    height: (panelTop + 14 - heroTop)
                        .clamp(0.0, double.infinity)
                        .toDouble(),
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 400),
                        opacity: _showLogin ? 0 : 1,
                        child: _buildHero(),
                      ),
                    ),
                  ),

                  // Seamless animated white wave.
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 750),
                    curve: Curves.easeInOutCubicEmphasized,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    top: _showLogin ? 78 : panelTop,
                    child: ClipPath(
                      clipper: _JivamiWaveClipper(),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFCFAFF), Colors.white],
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 450),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              fit: StackFit.expand,
                              alignment: Alignment.topCenter,
                              children: [
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child: _showLogin
                              ? _buildLoginContent()
                              : _buildOnboardingContent(),
                        ),
                      ),
                    ),
                  ),

                  // Header stays above every other layer.
                  Positioned(
                    top: 8,
                    left: 18,
                    right: 18,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: _showLogin
                          ? Align(
                              key: const ValueKey('back'),
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                onPressed: _showOnboarding,
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 28,
                                  color: darkText,
                                ),
                              ),
                            )
                          : Row(
                              key: const ValueKey('brand'),
                              children: [
                                const JivamiLogo(size: 38, showIcon: false),
                                const Spacer(),
                                TextButton(
                                  onPressed: _openLogin,
                                  child: Text(
                                    'Skip',
                                    style: GoogleFonts.inter(
                                      color: deepPurple,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Stack(
          children: [
            // Left property photograph.
            Positioned(
              top: height * 0.14,
              left: width * 0.035,
              width: width * 0.35,
              height: height * 0.49,
              child: _heroPhoto(
                'https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?auto=format&fit=crop&w=700&q=90',
              ),
            ),

            // Right property photograph.
            Positioned(
              top: height * 0.47,
              right: width * 0.035,
              width: width * 0.30,
              height: height * 0.40,
              child: _heroPhoto(
                'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?auto=format&fit=crop&w=600&q=90',
              ),
            ),
            // Main traveler.
            Positioned.fill(
              top: 2,
              bottom: 10,
              left: width * 0.04,
              right: width * 0.12,
              child: Transform.scale(
                scale: 1.05,
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  'assets/images/onboarding_woman.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ),
            // Soft grounding shadow beneath traveler and suitcase.
            Positioned(
              bottom: 10,
              left: width * 0.23,
              width: width * 0.43,
              height: 18,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF59418E).withValues(alpha: 0.18),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),

            // Small purple decorative accents.
            Positioned(
              top: height * 0.08,
              right: width * 0.28,
              child: CustomPaint(
                size: const Size(32, 32),
                painter: _JivamiAccentPainter(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _heroPhoto(String imageUrl) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(60),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(57),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const ColoredBox(
            color: Color(0xFFEDE7FF),
            child: Center(child: Icon(Icons.home_work_outlined, color: purple)),
          ),
        ),
      ),
    );
  }

  Widget _buildOnboardingContent() {
    return SingleChildScrollView(
      key: const ValueKey('onboarding-content'),
      padding: const EdgeInsets.fromLTRB(28, 54, 28, 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STAY SOMEWHERE SPECIAL',
            style: GoogleFonts.inter(
              fontSize: 10,
              letterSpacing: 1.8,
              fontWeight: FontWeight.w700,
              color: deepPurple,
            ),
          ),

          const SizedBox(height: 14),

          RichText(
            text: TextSpan(
              style: GoogleFonts.urbanist(
                fontSize: 39,
                height: 1.02,
                letterSpacing: -1.4,
                fontWeight: FontWeight.w800,
                color: darkText,
              ),
              children: const [
                TextSpan(text: 'Find your\n'),
                TextSpan(
                  text: 'perfect stay.',
                  style: TextStyle(color: deepPurple),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Text(
            'Beautiful homes. Memorable experiences.\n'
            'Discover Nigeria, your way.',
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.6,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 26),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: FilledButton(
              onPressed: _openLogin,
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                padding: const EdgeInsets.symmetric(horizontal: 9),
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
                        'Start exploring',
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
    );
  }

  Widget _buildLoginContent() {
    return SingleChildScrollView(
      key: const ValueKey('login-content'),
      padding: const EdgeInsets.fromLTRB(28, 55, 28, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back',
            style: GoogleFonts.urbanist(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: darkText,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Sign in to your Jivami account '
            'to continue exploring amazing stays.',
            style: GoogleFonts.inter(
              fontSize: 15,
              height: 1.45,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 34),

          _AuthField(
            controller: _emailController,
            hint: 'Email address',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 14),

          _AuthField(
            controller: _passwordController,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Forgot password?',
              style: GoogleFonts.inter(
                color: deepPurple,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: FilledButton(
              onPressed: _loading ? null : _login,
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                disabledBackgroundColor: purple.withValues(alpha: 0.55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      children: [
                        const SizedBox(width: 42),
                        Expanded(
                          child: Center(
                            child: Text(
                              'Sign In',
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

          const SizedBox(height: 28),

          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Don’t have an account? ',
                  style: GoogleFonts.inter(color: Colors.black54),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  child: Text(
                    'Sign up',
                    style: GoogleFonts.inter(
                      color: deepPurple,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
            blurRadius: 18,
            offset: const Offset(0, 7),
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

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  const _AuthField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.grey.shade600),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF2F1F6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF896AFB), width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 20),
      ),
    );
  }
}

class _JivamiWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;

    final depth = h < 70 ? h * 0.3 : 44.0;

    final path = Path();

    path.moveTo(0, depth);

    path.cubicTo(w * 0.12, 0, w * 0.29, depth, w * 0.52, depth * 0.80);

    path.cubicTo(w * 0.72, depth * 0.55, w * 0.87, 0, w, depth * 0.12);

    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant _JivamiWaveClipper oldClipper) {
    return false;
  }
}

class _JivamiAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF896AFB)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(5, 17), const Offset(14, 3), paint);

    canvas.drawLine(const Offset(13, 23), const Offset(29, 12), paint);

    canvas.drawLine(const Offset(17, 31), const Offset(33, 28), paint);
  }

  @override
  bool shouldRepaint(covariant _JivamiAccentPainter oldDelegate) {
    return false;
  }
}
