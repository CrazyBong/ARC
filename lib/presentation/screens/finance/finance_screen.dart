import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../../core/design/brut_theme.dart';
import '../../providers/finance_provider.dart';
import '../../../data/models/transaction_model.dart';

class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(financeNotifierProvider);
    final notifier = ref.read(financeNotifierProvider.notifier);
    final currencyFormat = NumberFormat.simpleCurrency();

    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        title: Text('FINANCE',
            style: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(PhosphorIconsBold.plusCircle, color: BrutColors.kBlack, size: 28),
            onPressed: () => context.push('/finance/add'),
          ),
        ],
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
            // Balance Card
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
                  Text(
                    'TOTAL BALANCE',
                    style: GoogleFonts.spaceMono(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: BrutColors.kBlack.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormat.format(notifier.balance),
                    style: GoogleFonts.archivoBlack(fontSize: 42),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),

            const SizedBox(height: 20),

            // Income/Expense Row
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'INCOME',
                    value: currencyFormat.format(notifier.totalIncome),
                    color: BrutColors.kMossGreen,
                    icon: PhosphorIconsFill.arrowCircleUp,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SummaryCard(
                    label: 'EXPENSES',
                    value: currencyFormat.format(notifier.totalExpenses),
                    color: BrutColors.kCoralBlush,
                    icon: PhosphorIconsFill.arrowCircleDown,
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1),

            const SizedBox(height: 32),

            Text('RECENT TRANSACTIONS',
                style: GoogleFonts.archivoBlack(fontSize: 20)),
            const SizedBox(height: 12),

            if (transactions.isEmpty)
              _EmptyFinanceState()
            else
              ...transactions.map((t) => _TransactionTile(transaction: t)),
            
            const SizedBox(height: 80), // Space for FAB-like feel
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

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
          Icon(icon, color: BrutColors.kBlack, size: 24),
          const SizedBox(height: 12),
          Text(label, style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, fontSize: 10)),
          Text(value, style: GoogleFonts.archivoBlack(fontSize: 16), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  final TransactionModel transaction;
  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyFormat = NumberFormat.simpleCurrency();
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        ref.read(financeNotifierProvider.notifier).deleteTransaction(transaction.id);
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        color: BrutColors.kCoralBlush,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(PhosphorIconsBold.trash, color: BrutColors.kSweetDaisy),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BrutColors.kSweetDaisy,
          border: BrutStyles.brutBorder,
          boxShadow: const [
            BoxShadow(color: BrutColors.kBlack, offset: Offset(2, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: transaction.isExpense ? BrutColors.kFuzzyPeach : BrutColors.kSage,
                border: Border.all(color: BrutColors.kBlack, width: 2),
              ),
              child: Icon(
                transaction.isExpense ? PhosphorIconsBold.arrowUpRight : PhosphorIconsBold.arrowDownLeft,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaction.title.toUpperCase(), style: GoogleFonts.archivoBlack(fontSize: 14)),
                  Text('${transaction.category.toUpperCase()} · ${dateFormat.format(transaction.date)}', 
                    style: GoogleFonts.spaceMono(fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Text(
              '${transaction.isExpense ? "-" : "+"}${currencyFormat.format(transaction.amount)}',
              style: GoogleFonts.archivoBlack(
                fontSize: 16,
                color: transaction.isExpense ? BrutColors.kCoralBlush : BrutColors.kMossGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFinanceState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(PhosphorIconsBold.receipt, size: 64, color: BrutColors.kBlack.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(
            'NO TRANSACTIONS YET',
            style: GoogleFonts.archivoBlack(color: BrutColors.kBlack.withValues(alpha: 0.3), fontSize: 16),
          ),
          Text(
            'START TRACKING YOUR GRIND.',
            style: GoogleFonts.spaceMono(color: BrutColors.kBlack.withValues(alpha: 0.3), fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
