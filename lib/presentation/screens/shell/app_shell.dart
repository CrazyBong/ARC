import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/design/brut_theme.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const AppShell({super.key, required this.child, required this.currentIndex});

  static const _tabs = [
    ('/', 0),
    ('/tasks', 1),
    ('/notes', 2),
    ('/finance', 3),
    ('/stats', 4),
    ('/profile', 5),
  ];

  void _onTabTap(BuildContext context, int index) {
    final route = _tabs[index].$1;
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Dot grid background
          Positioned.fill(
            child: CustomPaint(
              painter: _DotGridPainter(),
            ),
          ),
          child,
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: BrutColors.kSweetDaisy,
          border: Border(
            top: BorderSide(color: BrutColors.kBlack, width: BrutStyles.borderWidth),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                _NavItem(
                  icon: PhosphorIconsBold.house,
                  label: 'HOME',
                  selected: currentIndex == 0,
                  onTap: () => _onTabTap(context, 0),
                ),
                _NavItem(
                  icon: PhosphorIconsBold.listBullets,
                  label: 'TASKS',
                  selected: currentIndex == 1,
                  onTap: () => _onTabTap(context, 1),
                ),
                _NavItem(
                  icon: PhosphorIconsBold.note,
                  label: 'NOTES',
                  selected: currentIndex == 2,
                  onTap: () => _onTabTap(context, 2),
                ),
                _NavItem(
                  icon: PhosphorIconsBold.wallet,
                  label: 'FINANCE',
                  selected: currentIndex == 3,
                  onTap: () => _onTabTap(context, 3),
                ),
                _NavItem(
                  icon: PhosphorIconsBold.chartBar,
                  label: 'STATS',
                  selected: currentIndex == 4,
                  onTap: () => _onTabTap(context, 4),
                ),
                _NavItem(
                  icon: PhosphorIconsBold.user,
                  label: 'PROFILE',
                  selected: currentIndex == 5,
                  onTap: () => _onTabTap(context, 5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: selected ? BrutColors.kHoneysuckle : BrutColors.kSweetDaisy,
            border: selected
                ? const Border(
                    top: BorderSide(
                        color: BrutColors.kBlack, width: BrutStyles.borderWidth),
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: selected
                    ? BrutColors.kBlack
                    : BrutColors.kBlack.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.spaceMono(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: selected
                      ? BrutColors.kBlack
                      : BrutColors.kBlack.withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 30.0;
    final paint = Paint()
      ..color = BrutColors.kBlack.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
