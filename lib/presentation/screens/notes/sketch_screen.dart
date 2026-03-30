import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:signature/signature.dart';
import '../../../core/design/brut_theme.dart';

class SketchScreen extends StatefulWidget {
  final String? initialBase64;
  const SketchScreen({super.key, this.initialBase64});

  @override
  State<SketchScreen> createState() => _SketchScreenState();
}

class _SketchScreenState extends State<SketchScreen> {
  late SignatureController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 5,
      penColor: BrutColors.kBlack,
      exportBackgroundColor: Colors.transparent,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        title: Text('SKETCH', style: GoogleFonts.archivoBlack()),
        leading: IconButton(
          icon: const Icon(PhosphorIconsBold.x, color: BrutColors.kBlack),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(PhosphorIconsBold.trash, color: BrutColors.kBlack),
            onPressed: () => _controller.clear(),
          ),
          TextButton(
            onPressed: () async {
              if (_controller.isNotEmpty) {
                final Uint8List? data = await _controller.toPngBytes();
                if (data != null) {
                  final base64 = base64Encode(data);
                  if (context.mounted) Navigator.pop(context, base64);
                }
              } else {
                Navigator.pop(context);
              }
            },
            child: Text(
              'DONE',
              style: GoogleFonts.archivoBlack(color: BrutColors.kBlack),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: BrutColors.kBlack, height: 2.5),
        ),
      ),
      body: Signature(
        controller: _controller,
        backgroundColor: BrutColors.kSweetDaisy,
      ),
    );
  }
}
