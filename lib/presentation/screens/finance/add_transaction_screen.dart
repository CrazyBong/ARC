import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/design/brut_theme.dart';
import '../../providers/finance_provider.dart';
import '../../../data/models/transaction_model.dart';
import '../../../core/services/audio_service.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  bool _isExpense = true;
  String _selectedCategory = 'GENERAL';

  final _categories = [
    ('GENERAL', PhosphorIconsBold.tag),
    ('FOOD', PhosphorIconsBold.coffee),
    ('TRANSPORT', PhosphorIconsBold.car),
    ('WORK', PhosphorIconsBold.briefcase),
    ('FUN', PhosphorIconsBold.gameController),
    ('HEALTH', PhosphorIconsBold.heartbeat),
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final title = _titleController.text.trim();

    if (amount <= 0 || title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount and title')),
      );
      return;
    }

    final transaction = TransactionModel.create(
      amount: amount,
      title: title,
      category: _selectedCategory,
      isExpense: _isExpense,
    );

    ref.read(financeNotifierProvider.notifier).addTransaction(transaction);
    BrutAudioService.playSuccess();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        title: Text('NEW TRANSACTION',
            style: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(PhosphorIconsBold.caretLeft, color: BrutColors.kBlack),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: BrutColors.kBlack, height: 2.5),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount Input
            Text('AMOUNT', style: GoogleFonts.archivoBlack(fontSize: 14)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _isExpense ? BrutColors.kCoralBlush : BrutColors.kMossGreen,
                border: BrutStyles.brutBorder,
                boxShadow: BrutStyles.brutShadow,
              ),
              child: Row(
                children: [
                  Text(
                    _isExpense ? '-' : '+',
                    style: GoogleFonts.archivoBlack(fontSize: 32, color: BrutColors.kBlack),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                      style: GoogleFonts.archivoBlack(fontSize: 32, color: BrutColors.kBlack),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: GoogleFonts.archivoBlack(fontSize: 32, color: BrutColors.kBlack.withValues(alpha: 0.3)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Title Input
            Text('TITLE', style: GoogleFonts.archivoBlack(fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              style: GoogleFonts.spaceMono(fontSize: 18, color: BrutColors.kBlack, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'E.G. COFFEE, RENT, FREELANCE',
                hintStyle: GoogleFonts.spaceMono(fontSize: 12, color: BrutColors.kBlack.withValues(alpha: 0.4)),
                enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: BrutColors.kBlack, width: 2)),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: BrutColors.kBlack, width: 3)),
                filled: true,
                fillColor: BrutColors.kSweetDaisy,
              ),
            ),

            const SizedBox(height: 32),

            // Type Toggle
            Text('TYPE', style: GoogleFonts.archivoBlack(fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _TypeButton(
                    label: 'EXPENSE',
                    isSelected: _isExpense,
                    color: BrutColors.kCoralBlush,
                    onTap: () => setState(() => _isExpense = true),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _TypeButton(
                    label: 'INCOME',
                    isSelected: !_isExpense,
                    color: BrutColors.kMossGreen,
                    onTap: () => setState(() => _isExpense = false),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Category Picker
            Text('CATEGORY', style: GoogleFonts.archivoBlack(fontSize: 14)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _categories.map((c) => _CategoryChip(
                label: c.$1,
                icon: c.$2,
                isSelected: _selectedCategory == c.$1,
                onTap: () => setState(() => _selectedCategory = c.$1),
              )).toList(),
            ),

            const SizedBox(height: 60),

            // Save Button
            GestureDetector(
              onTap: _save,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: BrutColors.kBlack,
                  border: BrutStyles.brutBorder,
                  boxShadow: const [
                    BoxShadow(color: BrutColors.kCoralBlush, offset: Offset(6, 6)),
                  ],
                ),
                child: Center(
                  child: Text(
                    'ADD TRANSACTION',
                    style: GoogleFonts.archivoBlack(color: BrutColors.kSweetDaisy, fontSize: 20),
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

class _TypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : BrutColors.kSweetDaisy,
          border: BrutStyles.brutBorder,
          boxShadow: isSelected ? BrutStyles.brutShadow : null,
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.archivoBlack(
              fontSize: 14,
              color: BrutColors.kBlack,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? BrutColors.kHoneysuckle : BrutColors.kSweetDaisy,
          border: BrutStyles.brutBorder,
          boxShadow: isSelected ? const [BoxShadow(color: BrutColors.kBlack, offset: Offset(2, 2))] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
