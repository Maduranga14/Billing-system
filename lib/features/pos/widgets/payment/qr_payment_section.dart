import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';

class QrPaymentSection extends StatelessWidget {
  final double requiredAmount;

  const QrPaymentSection({
    super.key,
    required this.requiredAmount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Amount badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: colors.safetyOrange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.safetyOrange),
              ),
              child: Text(
                'PayNow Amount: ${Formatters.currency(requiredAmount)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.safetyOrange,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Placeholder QR Code Container
            Container(
              width: 220,
              height: 220,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.cardBorder, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Stylized QR pattern simulation
                  CustomPaint(
                    size: const Size(188, 188),
                    painter: _QrPatternPainter(color: const Color(0xFF1B242C)),
                  ),
                  // Center PayNow Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7A184A), // PayNow magenta
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Text(
                      'PayNow',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // UEN & Merchant details
            Text(
              'UEN: 202312345M',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'ProBuild Hardware & Tools Pte Ltd',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.subtext,
              ),
            ),
            const SizedBox(height: 12),

            // Scanner helper pill
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sensors, size: 16, color: colors.safetyOrange),
                const SizedBox(width: 8),
                Text(
                  'Waiting for customer scan...',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.subtext,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QrPatternPainter extends CustomPainter {
  final Color color;

  const _QrPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const gridSize = 19;
    final cellSize = size.width / gridSize;

    // Corner Finder Patterns (Top-Left, Top-Right, Bottom-Left)
    void drawFinder(double x, double y) {
      // Outer 7x7
      canvas.drawRect(Rect.fromLTWH(x, y, cellSize * 7, cellSize * 7), paint);
      // Inner clear 5x5
      final clearPaint = Paint()..color = Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(x + cellSize, y + cellSize, cellSize * 5, cellSize * 5),
        clearPaint,
      );
      // Center solid 3x3
      canvas.drawRect(
        Rect.fromLTWH(x + cellSize * 2, y + cellSize * 2, cellSize * 3, cellSize * 3),
        paint,
      );
    }

    drawFinder(0, 0);
    drawFinder(size.width - cellSize * 7, 0);
    drawFinder(0, size.height - cellSize * 7);

    // Decorative random-looking data blocks
    const pattern = [
      0x5A, 0xA5, 0x3C, 0xC3, 0x0F, 0xF0, 0x66, 0x99, 0x55, 0xAA,
      0x33, 0xCC, 0x1E, 0xE1, 0x78, 0x87, 0x4B, 0xB4, 0x2D, 0xD2,
    ];

    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        // Skip finder areas
        if ((r < 7 && c < 7) ||
            (r < 7 && c >= gridSize - 7) ||
            (r >= gridSize - 7 && c < 7)) {
          continue;
        }
        // Skip center area for PayNow badge
        if (r >= 7 && r <= 11 && c >= 6 && c <= 12) {
          continue;
        }

        final seed = pattern[(r * 3 + c * 7) % pattern.length];
        if ((seed ^ (r + c)) % 3 == 0) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * cellSize, r * cellSize, cellSize * 0.9, cellSize * 0.9),
              const Radius.circular(1.5),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
