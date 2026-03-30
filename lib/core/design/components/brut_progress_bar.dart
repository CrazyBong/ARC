import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../brut_theme.dart';

class BrutProgressBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final String label;

  const BrutProgressBar({
    super.key,
    required this.progress,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: BrutColors.kSweetDaisy,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
        borderRadius: BrutStyles.zeroRadius,
      ),
      child: Stack(
        children: [
          // Animated Fill Layer
          LayoutBuilder(
            builder: (context, constraints) {
              final targetWidth = constraints.maxWidth * progress.clamp(0.0, 1.0);
              
              return Container(
                color: BrutColors.kHoneysuckle,
                width: targetWidth,
                height: double.infinity,
              ).animate(target: 1.0).custom(
                duration: 1000.ms,
                curve: Curves.fastOutSlowIn, // Smooth Apple-like easing
                builder: (context, value, child) {
                  return Container(
                    decoration: BoxDecoration(
                      color: BrutColors.kHoneysuckle,
                      border: Border(
                        right: value * progress > 0 
                            ? const BorderSide(color: BrutColors.kBlack, width: BrutStyles.borderWidth)
                            : BorderSide.none,
                      ),
                    ),
                    width: targetWidth * value,
                    height: double.infinity,
                  );
                },
              );
            },
          ),
          
          // Label Layer centered
          Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: BrutColors.kBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
