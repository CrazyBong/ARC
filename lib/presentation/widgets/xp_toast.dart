import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/design/brut_theme.dart';

class XpToast extends StatelessWidget {
  final String text;
  const XpToast({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: BrutColors.kHoneysuckle,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Text(
        text,
        style: GoogleFonts.archivoBlack(fontSize: 22, color: BrutColors.kBlack),
      ),
    )
        .animate()
        .fadeIn(duration: 200.ms)
        .slideY(begin: 0.3, duration: 300.ms, curve: Curves.easeOutBack)
        .then(delay: 1200.ms)
        .fadeOut(duration: 300.ms)
        .slideY(end: -0.5);
  }
}
