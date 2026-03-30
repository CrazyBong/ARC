import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/design/brut_theme.dart';

class BrutDrawingCanvas extends StatefulWidget {
  final Function(Uint8List?) onSave;
  final VoidCallback onCancel;

  const BrutDrawingCanvas({
    super.key,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<BrutDrawingCanvas> createState() => _BrutDrawingCanvasState();
}

class _BrutDrawingCanvasState extends State<BrutDrawingCanvas> {
  late SignatureController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 4,
      penColor: BrutColors.kBlack,
      exportBackgroundColor: BrutColors.kSweetDaisy,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BrutColors.kSweetDaisy,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: BrutColors.kBlack, width: 2.5)),
            ),
            child: Row(
              children: [
                Text('SKETCH TOOL', style: GoogleFonts.archivoBlack(fontSize: 14)),
                const Spacer(),
                IconButton(
                  icon: const Icon(PhosphorIconsBold.trash, size: 20),
                  onPressed: () => _controller.clear(),
                ),
              ],
            ),
          ),
          Expanded(
            child: Signature(
              controller: _controller,
              backgroundColor: BrutColors.kSweetDaisy,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: BrutColors.kBlack, width: 2.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: widget.onCancel,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: BrutStyles.brutBorder,
                        color: BrutColors.kSweetDaisy,
                      ),
                      child: Text('CANCEL',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.archivoBlack(fontSize: 12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      final data = await _controller.toPngBytes();
                      widget.onSave(data);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: BrutStyles.brutBorder,
                        color: BrutColors.kHoneysuckle,
                        boxShadow: BrutStyles.brutShadow,
                      ),
                      child: Text('SAVE SKETCH',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.archivoBlack(fontSize: 12)),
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
