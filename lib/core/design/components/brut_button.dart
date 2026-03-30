import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../brut_theme.dart';

class BrutButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isDanger;
  final bool isFullWidth;
  final IconData? icon;

  const BrutButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
    this.isFullWidth = false,
    this.icon,
  });

  @override
  State<BrutButton> createState() => _BrutButtonState();
}

class _BrutButtonState extends State<BrutButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    widget.onPressed();
    HapticFeedback.mediumImpact();
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDanger ? BrutColors.kCoralBlush : BrutColors.kHoneysuckle;
    final textColor = widget.isDanger ? BrutColors.kSweetDaisy : BrutColors.kBlack;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedContainer(
        // Slow 'Apple-like' ease curve for releasing, fast for pressing down
        duration: Duration(milliseconds: _isPressed ? 100 : 250), 
        curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
        transform: Matrix4.translationValues(
          _isPressed ? 3.0 : 0.0,
          _isPressed ? 3.0 : 0.0,
          0,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          border: BrutStyles.brutBorder,
          borderRadius: BrutStyles.zeroRadius,
          boxShadow: [
            BoxShadow(
              color: BrutColors.kBlack,
              offset: Offset(_isPressed ? 0 : 4, _isPressed ? 0 : 4),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        width: widget.isFullWidth ? double.infinity : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: textColor, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              widget.label.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: textColor,
                    letterSpacing: 1.2,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
