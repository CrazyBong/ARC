import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/design/brut_theme.dart';
import '../../../core/services/calendar_service.dart';
import '../../providers/profile_provider.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: BrutColors.kHoneysuckle,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  border: BrutStyles.brutBorder,
                  boxShadow: BrutStyles.brutShadow,
                  image: const DecorationImage(
                    image: AssetImage('assets/logo.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.5, 0.5)),
              const SizedBox(height: 32),
              Text(
                'WELCOME TO\nARC.',
                style: GoogleFonts.archivoBlack(
                  fontSize: 48,
                  height: 1.0,
                  color: BrutColors.kBlack,
                ),
              ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2),
              const SizedBox(height: 24),
              Text(
                'THE AGGRESSIVE TASK MANAGER FOR DEEP FOCUS.',
                style: GoogleFonts.spaceMono(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: BrutColors.kBlack,
                ),
              ).animate().fadeIn(duration: 600.ms, delay: 200.ms),
              const Spacer(),
              _OnboardingStep(
                icon: PhosphorIconsBold.calendarCheck,
                title: 'SYNC CALENDAR',
                description: 'Sync your Google Calendar to see your deadline directly in ARC.',
                onTap: () async {
                  final success = await CalendarService().signIn();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? 'SYNCED TO THE CLOUD, WARRIOR.' : 'SYNC FAILED. NO WEAKNESS ALLOWED.'),
                        backgroundColor: success ? BrutColors.kMossGreen : BrutColors.kCoralBlush,
                      ),
                    );
                  }
                },
              ).animate().fadeIn(duration: 400.ms, delay: 400.ms).slideY(begin: 0.1),
              const SizedBox(height: 20),
              const _OnboardingStep(
                icon: PhosphorIconsBold.bellRinging,
                title: 'STAY SHARP',
                description: 'Get slang-filled notifications every 4-6 hours to keep you grinding.',
                onTap: null, // Just info
              ).animate().fadeIn(duration: 400.ms, delay: 600.ms).slideY(begin: 0.1),
              const Spacer(),
              Semantics(
                label: 'Complete onboarding and start application',
                button: true,
                child: GestureDetector(
                  onTap: () async {
                    final profile = ref.read(profileNotifierProvider);
                    profile.onboardingCompleted = true;
                    await ref.read(profileNotifierProvider.notifier).updateName(profile.displayName);
                    if (context.mounted) context.go('/');
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: BrutColors.kBlack,
                      border: BrutStyles.brutBorder,
                      boxShadow: const [
                        BoxShadow(
                          color: BrutColors.kCoralBlush,
                          offset: Offset(6, 6),
                          blurRadius: 0,
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'START GRINDING',
                        style: GoogleFonts.archivoBlack(
                          color: BrutColors.kSweetDaisy,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ).animate().scale(delay: 800.ms, duration: 400.ms, curve: Curves.elasticOut),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;

  const _OnboardingStep({
    required this.icon,
    required this.title,
    required this.description,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BrutColors.kSweetDaisy,
          border: BrutStyles.brutBorder,
          boxShadow: BrutStyles.brutShadow,
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: BrutColors.kBlack),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.archivoBlack(fontSize: 18),
                  ),
                  Text(
                    description,
                    style: GoogleFonts.spaceMono(fontSize: 12),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(PhosphorIconsBold.caretRight, size: 24),
          ],
        ),
      ),
    );
  }
}
