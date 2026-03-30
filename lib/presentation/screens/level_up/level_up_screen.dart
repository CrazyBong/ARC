import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';

import '../../../core/design/brut_theme.dart';
import '../../../core/design/components/brut_button.dart';

class LevelUpScreen extends StatefulWidget {
  final int newLevel;
  const LevelUpScreen({super.key, required this.newLevel});

  @override
  State<LevelUpScreen> createState() => _LevelUpScreenState();
}

class _LevelUpScreenState extends State<LevelUpScreen> {
  late ConfettiController _confetti;

  String _getLevelTitle(int level) {
    if (level >= 50) return 'THE UNDYING';
    if (level >= 35) return 'LEGENDARY TASKER';
    if (level >= 25) return 'EFFICIENCY MASTER';
    if (level >= 18) return 'DEADLINE DESTROYER';
    if (level >= 12) return 'TASK OVERLORD';
    if (level >= 8) return 'FOCUS WARRIOR';
    if (level >= 5) return 'PRODUCTIVITY GRUNT';
    if (level >= 3) return 'TASK APPRENTICE';
    return 'ROOKIE';
  }

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confetti.play();
      HapticFeedback.heavyImpact();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrutColors.kBlack,
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [
              BrutColors.kHoneysuckle,
              BrutColors.kFuzzyPeach,
              BrutColors.kSage,
              BrutColors.kCoralBlush,
              BrutColors.kSweetDaisy,
            ],
            numberOfParticles: 30,
            gravity: 0.2,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'LEVEL UP!',
                    style: GoogleFonts.archivoBlack(
                        fontSize: 18, color: BrutColors.kHoneysuckle),
                  )
                      .animate()
                      .fadeIn(duration: 300.ms),

                  const SizedBox(height: 12),

                  Text(
                    'LVL ${widget.newLevel}',
                    style: GoogleFonts.archivoBlack(
                        fontSize: 72, color: BrutColors.kSweetDaisy),
                  )
                      .animate()
                      .scale(
                          begin: const Offset(0.5, 0.5),
                          duration: 500.ms,
                          curve: Curves.easeOutBack)
                      .fadeIn(),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: BrutColors.kHoneysuckle,
                      border: BrutStyles.brutBorder,
                      boxShadow: BrutStyles.brutShadow,
                    ),
                    child: Text(
                      _getLevelTitle(widget.newLevel),
                      style: GoogleFonts.archivoBlack(
                          fontSize: 16, color: BrutColors.kBlack),
                    ),
                  )
                      .animate(delay: 400.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.3),

                  const SizedBox(height: 48),

                  Text(
                    'NEW TITLE UNLOCKED',
                    style: GoogleFonts.spaceMono(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: BrutColors.kSweetDaisy.withValues(alpha: 0.6)),
                  )
                      .animate(delay: 600.ms)
                      .fadeIn(),

                  const SizedBox(height: 48),

                  BrutButton(
                    label: 'CLAIM YOUR GLORY',
                    onPressed: () => Navigator.of(context).pop(),
                  )
                      .animate(delay: 800.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.5),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
