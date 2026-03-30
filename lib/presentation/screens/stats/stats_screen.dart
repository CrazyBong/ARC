import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/design/brut_theme.dart';
import '../../providers/task_provider.dart';
import '../../providers/profile_provider.dart';
import '../../../data/models/task_model.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskNotifierProvider);
    final profile = ref.watch(profileNotifierProvider);

    final done = tasks.where((t) => t.isDone).length;
    final total = tasks.length;
    final high = tasks.where((t) => t.isDone && t.priority == 2).length;
    final med = tasks.where((t) => t.isDone && t.priority == 1).length;
    final low = tasks.where((t) => t.isDone && t.priority == 0).length;
    final onTime = tasks
        .where((t) =>
            t.isDone &&
            t.dueDate != null &&
            t.completedAt != null &&
            !t.completedAt!.isAfter(t.dueDate!))
        .length;
    final completionRate = total == 0 ? 0 : (done / total * 100).round();

    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        title: Text('STATS',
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
            // 4-up overview grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _OverviewCard(
                    value: '$done',
                    label: 'TASKS DONE',
                    color: BrutColors.kSage),
                _OverviewCard(
                    value: '${profile.currentStreak}d',
                    label: 'STREAK',
                    color: BrutColors.kHoneysuckle),
                _OverviewCard(
                    value: '$completionRate%',
                    label: 'COMPLETION',
                    color: BrutColors.kFuzzyPeach),
                _OverviewCard(
                    value: 'LVL ${profile.level}',
                    label: 'CURRENT LEVEL',
                    color: BrutColors.kCoralBlush),
              ],
            ).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 32),

            // Priority breakdown
            Text('PRIORITY BREAKDOWN',
                style: GoogleFonts.archivoBlack(fontSize: 20)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _PriorityBlock(
                        label: 'HIGH',
                        count: high,
                        color: BrutColors.kCoralBlush)),
                const SizedBox(width: 12),
                Expanded(
                    child: _PriorityBlock(
                        label: 'MED',
                        count: med,
                        color: BrutColors.kHoneysuckle)),
                const SizedBox(width: 12),
                Expanded(
                    child: _PriorityBlock(
                        label: 'LOW',
                        count: low,
                        color: BrutColors.kSage)),
              ],
            ).animate().fadeIn(duration: 400.ms, delay: 100.ms),

            const SizedBox(height: 32),

            // Total XP
            Text('XP EARNED',
                style: GoogleFonts.archivoBlack(fontSize: 20)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: BrutColors.kHoneysuckle,
                border: BrutStyles.brutBorder,
                boxShadow: BrutStyles.brutShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${profile.totalXP} XP',
                    style: GoogleFonts.archivoBlack(fontSize: 40),
                  ),
                  Text(
                    'TOTAL LIFETIME XP · LEVEL ${profile.level} ${profile.levelTitle}',
                    style: GoogleFonts.spaceMono(
                        fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 200.ms),

            const SizedBox(height: 32),

            // Weekly Activity Chart
            Text('WEEKLY ACTIVITY',
                style: GoogleFonts.archivoBlack(fontSize: 20)),
            const SizedBox(height: 12),
            Container(
              height: 200,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: BrutColors.kSweetDaisy,
                border: BrutStyles.brutBorder,
                boxShadow: BrutStyles.brutShadow,
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (tasks.where((t) => t.isDone).length.toDouble() + 5),
                  barTouchData: const BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i > 6) return const SizedBox();
                          final day = DateTime.now().subtract(Duration(days: 6 - i));
                          final weekdayStr = ['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1];
                          return Text(
                            weekdayStr,
                            style: GoogleFonts.spaceMono(
                                fontWeight: FontWeight.bold, fontSize: 12),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (i) {
                    final day = DateTime.now().subtract(Duration(days: 6 - i));
                    final count = tasks.where((t) => 
                      t.isDone && 
                      t.completedAt != null &&
                      t.completedAt!.year == day.year &&
                      t.completedAt!.month == day.month &&
                      t.completedAt!.day == day.day
                    ).length;

                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          color: BrutColors.kBlack,
                          width: 16,
                          borderRadius: BorderRadius.zero,
                          borderSide: const BorderSide(color: BrutColors.kBlack, width: 0),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 300.ms),

            const SizedBox(height: 32),

            // On-time stats
            if (done > 0) ...[
              Text('ON-TIME RATE',
                  style: GoogleFonts.archivoBlack(fontSize: 20)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: BrutColors.kSweetDaisy,
                  border: BrutStyles.brutBorder,
                  boxShadow: BrutStyles.brutShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('$onTime',
                            style: GoogleFonts.archivoBlack(fontSize: 36)),
                        Text(' / $done',
                            style: GoogleFonts.spaceMono(
                                fontSize: 18, fontWeight: FontWeight.bold,
                                color: BrutColors.kBlack.withValues(alpha: 0.5))),
                      ],
                    ),
                    Text('TASKS COMPLETED ON TIME',
                        style: GoogleFonts.spaceMono(
                            fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
            ],

            const SizedBox(height: 32),

            // Category breakdown
            if (tasks.isNotEmpty) ...[
              Text('CATEGORIES',
                  style: GoogleFonts.archivoBlack(fontSize: 20)),
              const SizedBox(height: 12),
              ..._buildCategoryBreakdown(tasks.toList()),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCategoryBreakdown(Iterable<TaskModel> tasks) {
    final cats = <String, int>{};
    for (final t in tasks) {
      cats[t.categoryId] = (cats[t.categoryId] ?? 0) + 1;
    }
    final colors = [
      BrutColors.kFuzzyPeach,
      BrutColors.kSage,
      BrutColors.kHoneysuckle,
      BrutColors.kCoralBlush,
      BrutColors.kMossGreen,
    ];
    int i = 0;
    return cats.entries.map((e) {
      final color = colors[i++ % colors.length];
      final pct = (e.value / tasks.length * 100).round();
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color,
            border: BrutStyles.brutBorder,
            boxShadow: BrutStyles.brutShadow,
          ),
          child: Row(
            children: [
              Expanded(
                  child: Text(e.key.toUpperCase(),
                      style: GoogleFonts.archivoBlack(fontSize: 16))),
              Text('${e.value} tasks · $pct%',
                  style: GoogleFonts.spaceMono(
                      fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }).toList();
  }
}

class _OverviewCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _OverviewCard(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: GoogleFonts.archivoBlack(fontSize: 26)),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.spaceMono(
                  fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _PriorityBlock extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _PriorityBlock(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$count',
              style: GoogleFonts.archivoBlack(fontSize: 28)),
          Text(label,
              style: GoogleFonts.spaceMono(
                  fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
