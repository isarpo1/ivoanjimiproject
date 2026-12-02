import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class JivamiLogo extends StatelessWidget {
  final double size;
  final bool showIcon;

  const JivamiLogo({super.key, this.size = 28, this.showIcon = true});

  static const purple = Color(0xFF896AFB);
  static const dark = Color(0xFF181820);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showIcon) ...[
          Container(
            width: size * 1.45,
            height: size * 1.45,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: purple,
              borderRadius: BorderRadius.circular(size * 0.42),
            ),
            child: Text(
              'j.',
              style: GoogleFonts.urbanist(
                fontSize: size * 1.15,
                fontWeight: FontWeight.w800,
                height: 1,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        RichText(
          text: TextSpan(
            style: GoogleFonts.urbanist(
              fontSize: size,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
              color: dark,
            ),
            children: const [
              TextSpan(text: 'jivami'),
              TextSpan(
                text: '.',
                style: TextStyle(color: purple),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
