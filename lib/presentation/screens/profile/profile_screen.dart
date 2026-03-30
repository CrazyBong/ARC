import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/design/brut_theme.dart';
import '../../../core/design/components/brut_progress_bar.dart';
import '../../providers/profile_provider.dart';
import '../../providers/task_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);
    final tasks = ref.watch(taskNotifierProvider);
    final done = tasks.where((t) => t.isDone).toList();

    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        title: Text('PROFILE',
            style: GoogleFonts.archivoBlack(
                color: BrutColors.kBlack, fontSize: 20)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: BrutColors.kBlack, height: 2.5),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: BrutColors.kHoneysuckle,
                border: BrutStyles.brutBorder,
                boxShadow: BrutStyles.brutShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Semantics(
                        label: 'Change profile picture',
                        button: true,
                        child: GestureDetector(
                          onTap: () async {
                            final picker = ImagePicker();
                            final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                            if (image != null) {
                              final bytes = await image.readAsBytes();
                              final base64Image = base64Encode(bytes);
                              ref.read(profileNotifierProvider.notifier).updateProfileImage(base64Image);
                            }
                          },
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: BrutColors.kFuzzyPeach,
                              border: BrutStyles.brutBorder,
                              boxShadow: BrutStyles.brutShadow,
                              image: (() {
                                if (profile.profileImageBase64 != null) {
                                  try {
                                    return DecorationImage(
                                      image: MemoryImage(base64Decode(profile.profileImageBase64!)),
                                      fit: BoxFit.cover,
                                    );
                                  } catch (_) {
                                    return null;
                                  }
                                }
                                return null;
                              })(),
                            ),
                            child: profile.profileImageBase64 == null
                                ? Center(
                                    child: Text(
                                      profile.displayName.isNotEmpty
                                          ? profile.displayName[0].toUpperCase()
                                          : 'W',
                                      style: GoogleFonts.archivoBlack(
                                          fontSize: 32, color: BrutColors.kBlack),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profile.displayName.toUpperCase(),
                              style:
                                  GoogleFonts.archivoBlack(fontSize: 22)),
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: BrutColors.kBlack,
                              border: BrutStyles.brutBorder,
                            ),
                            child: Text(
                              profile.levelTitle,
                              style: GoogleFonts.spaceMono(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: BrutColors.kHoneysuckle),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('LVL ${profile.level}',
                      style: GoogleFonts.archivoBlack(fontSize: 36)),
                  const SizedBox(height: 12),
                  BrutProgressBar(
                    progress: profile.levelProgress,
                    label:
                        '${profile.xpInCurrentLevel} / ${profile.xpRequiredForLevel} XP',
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

            const SizedBox(height: 20),

            // Stats row
            Row(
              children: [
                Expanded(
                    child: _StatCard(
                        label: 'STREAK',
                        value: '${profile.currentStreak}',
                        unit: 'DAYS',
                        color: BrutColors.kSage)),
                const SizedBox(width: 12),
                Expanded(
                    child: _StatCard(
                        label: 'TOTAL XP',
                        value: '${profile.totalXP}',
                        unit: 'XP',
                        color: BrutColors.kHoneysuckle)),
                const SizedBox(width: 12),
                Expanded(
                    child: _StatCard(
                        label: 'TASKS',
                        value: '${profile.tasksCompleted}',
                        unit: 'DONE',
                        color: BrutColors.kFuzzyPeach)),
              ],
            ).animate().fadeIn(duration: 400.ms, delay: 150.ms),

            const SizedBox(height: 24),

            // Recent completions
            Text('RECENT WINS',
                style: GoogleFonts.archivoBlack(fontSize: 20)),
            const SizedBox(height: 12),
            if (done.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: BrutStyles.brutBorder,
                  color: BrutColors.kSweetDaisy,
                ),
                child: Text('NO COMPLETED TASKS YET. GET TO WORK.',
                    style: GoogleFonts.spaceMono(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              )
            else
              ...done.reversed.take(5).map(
                    (t) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: BrutColors.kSage,
                        border: BrutStyles.brutBorder,
                        boxShadow: BrutStyles.brutShadow,
                      ),
                      child: Row(
                        children: [
                          const Icon(PhosphorIconsBold.check,
                              size: 16, color: BrutColors.kBlack),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(t.title,
                                  style: GoogleFonts.spaceMono(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.lineThrough))),
                          Text('+${t.xpReward} XP',
                              style: GoogleFonts.spaceMono(
                                  fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.spaceMono(
                  fontSize: 9, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value,
              style:
                  GoogleFonts.archivoBlack(fontSize: 22)),
          Text(unit,
              style: GoogleFonts.spaceMono(fontSize: 9)),
        ],
      ),
    );
  }
}
