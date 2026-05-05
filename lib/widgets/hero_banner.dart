import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class HeroBanner extends StatelessWidget {
  final String lang;
  final bool isDark;

  const HeroBanner({
    super.key,
    required this.lang,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.emeraldShadowLight : AppColors.forest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.forest).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background pattern
            Positioned.fill(
              child: CustomPaint(
                painter: _CityScapePainter(isDark: isDark),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: lang == 'ar'
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 80),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: (isDark
                              ? AppColors.emeraldShadowDark
                              : const Color(0xFF1B5E20))
                          .withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      AppStrings.get('heroText', lang),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        height: 1.5,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign:
                          lang == 'ar' ? TextAlign.right : TextAlign.left,
                      textDirection:
                          lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityScapePainter extends CustomPainter {
  final bool isDark;

  _CityScapePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark
          ? AppColors.emeraldShadowLight
          : const Color(0xFF9DC08B).withValues(alpha: 0.3);

    // Light green sky area
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.6),
      bgPaint,
    );

    // Ground
    final groundPaint = Paint()
      ..color = isDark
          ? const Color(0xFF2A5240)
          : const Color(0xFF7CB342).withValues(alpha: 0.4);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.15),
      groundPaint,
    );

    // Buildings
    final buildingPaint = Paint()
      ..color = isDark
          ? const Color(0xFF3A7D5C).withValues(alpha: 0.7)
          : const Color(0xFF558B2F).withValues(alpha: 0.5);

    // Building 1 - Left mosque/dome
    _drawBuilding(canvas, size.width * 0.05, size.height * 0.15,
        size.width * 0.12, size.height * 0.45, buildingPaint);
    _drawDome(canvas, size.width * 0.11, size.height * 0.15,
        size.width * 0.06, buildingPaint);

    // Building 2 - Tall tower
    _drawBuilding(canvas, size.width * 0.2, size.height * 0.08,
        size.width * 0.08, size.height * 0.52, buildingPaint);
    _drawTriangleRoof(canvas, size.width * 0.2, size.height * 0.08,
        size.width * 0.08, buildingPaint);

    // Building 3 - Center government building
    final mainBuildingPaint = Paint()
      ..color = isDark
          ? const Color(0xFF4A8F6E).withValues(alpha: 0.6)
          : const Color(0xFF689F38).withValues(alpha: 0.5);
    _drawBuilding(canvas, size.width * 0.32, size.height * 0.12,
        size.width * 0.18, size.height * 0.48, mainBuildingPaint);
    _drawDome(canvas, size.width * 0.41, size.height * 0.12,
        size.width * 0.08, mainBuildingPaint);

    // Building 4 - Right side
    _drawBuilding(canvas, size.width * 0.55, size.height * 0.2,
        size.width * 0.1, size.height * 0.4, buildingPaint);

    // Building 5 - Far right
    _drawBuilding(canvas, size.width * 0.7, size.height * 0.1,
        size.width * 0.12, size.height * 0.5, buildingPaint);
    _drawTriangleRoof(canvas, size.width * 0.7, size.height * 0.1,
        size.width * 0.12, buildingPaint);

    // Building 6
    _drawBuilding(canvas, size.width * 0.85, size.height * 0.18,
        size.width * 0.1, size.height * 0.42, buildingPaint);

    // Trees
    final treePaint = Paint()
      ..color = isDark
          ? const Color(0xFF2E7D32).withValues(alpha: 0.8)
          : const Color(0xFF388E3C).withValues(alpha: 0.6);

    _drawTree(canvas, size.width * 0.15, size.height * 0.42, 8, treePaint);
    _drawTree(canvas, size.width * 0.48, size.height * 0.45, 10, treePaint);
    _drawTree(canvas, size.width * 0.65, size.height * 0.40, 9, treePaint);
    _drawTree(canvas, size.width * 0.88, size.height * 0.43, 7, treePaint);

    // People silhouettes
    final peoplePaint = Paint()
      ..color = isDark
          ? const Color(0xFF4CAF50).withValues(alpha: 0.5)
          : const Color(0xFF33691E).withValues(alpha: 0.4);

    _drawPerson(canvas, size.width * 0.25, size.height * 0.48, peoplePaint);
    _drawPerson(canvas, size.width * 0.42, size.height * 0.50, peoplePaint);
    _drawPerson(canvas, size.width * 0.58, size.height * 0.47, peoplePaint);
    _drawPerson(canvas, size.width * 0.75, size.height * 0.49, peoplePaint);
  }

  void _drawBuilding(
      Canvas canvas, double x, double y, double w, double h, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(2),
      ),
      paint,
    );

    // Windows
    final windowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3);
    for (double wy = y + h * 0.15; wy < y + h * 0.8; wy += h * 0.2) {
      for (double wx = x + w * 0.2; wx < x + w * 0.8; wx += w * 0.35) {
        canvas.drawRect(
          Rect.fromLTWH(wx, wy, w * 0.15, h * 0.08),
          windowPaint,
        );
      }
    }
  }

  void _drawDome(
      Canvas canvas, double cx, double y, double radius, Paint paint) {
    canvas.drawArc(
      Rect.fromCenter(
          center: Offset(cx, y), width: radius * 2, height: radius * 1.5),
      3.14,
      3.14,
      true,
      paint,
    );
  }

  void _drawTriangleRoof(
      Canvas canvas, double x, double y, double w, Paint paint) {
    final path = Path()
      ..moveTo(x, y)
      ..lineTo(x + w / 2, y - w * 0.3)
      ..lineTo(x + w, y)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawTree(
      Canvas canvas, double x, double y, double radius, Paint paint) {
    // Trunk
    final trunkPaint = Paint()
      ..color = paint.color.withValues(alpha: 0.8);
    canvas.drawRect(
      Rect.fromLTWH(x - 1.5, y, 3, radius * 1.2),
      trunkPaint,
    );
    // Foliage
    canvas.drawCircle(Offset(x, y), radius, paint);
    canvas.drawCircle(Offset(x - radius * 0.4, y + radius * 0.3),
        radius * 0.7, paint);
    canvas.drawCircle(Offset(x + radius * 0.4, y + radius * 0.3),
        radius * 0.7, paint);
  }

  void _drawPerson(Canvas canvas, double x, double y, Paint paint) {
    // Head
    canvas.drawCircle(Offset(x, y - 8), 3, paint);
    // Body
    canvas.drawRect(Rect.fromLTWH(x - 2, y - 5, 4, 10), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
