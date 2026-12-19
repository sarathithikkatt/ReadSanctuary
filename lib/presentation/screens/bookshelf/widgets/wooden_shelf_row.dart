import 'package:flutter/material.dart';

import '../../../../core/theme/shelf_themes.dart';

export '../../../../core/theme/shelf_themes.dart';

/// CustomPainter rendering the 2.5D wooden shelf:
/// 1. Top perspective trapezoid surface with wood gradient/highlights.
/// 2. Front wooden fascia with top bevel highlight and bottom shadow groove.
/// 3. Soft bottom drop shadow cast onto the wall below.
class WoodenShelfPainter extends CustomPainter {
  final ShelfWoodTheme woodTheme;
  final double topSurfaceDepth;
  final double fasciaHeight;
  final double shadowDepth;

  WoodenShelfPainter({
    required this.woodTheme,
    this.topSurfaceDepth = 14.0,
    this.fasciaHeight = 18.0,
    this.shadowDepth = 10.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;

    // 1. Top Surface Perspective Trapezoid
    final topSurfacePath = Path()
      ..moveTo(0, topSurfaceDepth)
      ..lineTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, topSurfaceDepth)
      ..close();

    final topSurfacePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          woodTheme.topSurfaceBack,
          woodTheme.topSurfaceFront,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, topSurfaceDepth));

    canvas.drawPath(topSurfacePath, topSurfacePaint);

    // Subtle contact shadow where books meet shelf back edge
    final backEdgePaint = Paint()
      ..color = Colors.black.withOpacity(0.25)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset.zero, Offset(w, 0), backEdgePaint);

    // 2. Front Fascia
    final fasciaRect = Rect.fromLTWH(0, topSurfaceDepth, w, fasciaHeight);
    final fasciaPaint = Paint()..color = woodTheme.fasciaColor;
    canvas.drawRect(fasciaRect, fasciaPaint);

    // Top Bevel Highlight Line
    final highlightPaint = Paint()
      ..color = woodTheme.fasciaHighlight
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, topSurfaceDepth),
      Offset(w, topSurfaceDepth),
      highlightPaint,
    );

    // Bottom Fascia Groove Shadow Line
    final bottomGroovePaint = Paint()
      ..color = woodTheme.fasciaShadow
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, topSurfaceDepth + fasciaHeight),
      Offset(w, topSurfaceDepth + fasciaHeight),
      bottomGroovePaint,
    );

    // 3. Soft Drop Shadow below the fascia onto the wall
    final shadowRect = Rect.fromLTWH(
      0,
      topSurfaceDepth + fasciaHeight,
      w,
      shadowDepth,
    );
    final shadowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withOpacity(0.35),
          Colors.black.withOpacity(0.12),
          Colors.transparent,
        ],
      ).createShader(shadowRect);

    canvas.drawRect(shadowRect, shadowPaint);
  }

  @override
  bool shouldRepaint(covariant WoodenShelfPainter oldDelegate) {
    return oldDelegate.woodTheme != woodTheme ||
        oldDelegate.topSurfaceDepth != topSurfaceDepth ||
        oldDelegate.fasciaHeight != fasciaHeight;
  }
}

/// A complete 2.5D Wooden Shelf Row containing books and props.
/// Supports horizontal scrolling and optional drag-and-drop reordering.
class WoodenShelfRow extends StatelessWidget {
  final String shelfId;
  final String shelfName;
  final String woodThemeId;
  final String wallThemeId;
  final String lightingStyleId;
  final Color? wallColor;
  final List<Widget> items;
  final bool isReorderable;
  final ReorderCallback? onReorder;
  final double shelfHeight;

  const WoodenShelfRow({
    super.key,
    required this.shelfId,
    required this.shelfName,
    this.woodThemeId = 'oak',
    this.wallThemeId = 'warm_cream',
    this.lightingStyleId = 'none',
    this.wallColor,
    required this.items,
    this.isReorderable = true,
    this.onReorder,
    this.shelfHeight = 200.0,
  });

  Widget? _buildLightingOverlay(ShelfLightingStyle style) {
    switch (style) {
      case ShelfLightingStyle.none:
        return null;
      case ShelfLightingStyle.warmSconce:
        return IgnorePointer(
          child: Container(
            key: const Key('shelf_lighting_overlay_warm_sconce'),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.1,
                colors: [
                  const Color(0xFFFFD98E).withOpacity(0.28),
                  const Color(0xFFFFB74D).withOpacity(0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      case ShelfLightingStyle.fairyLights:
        return IgnorePointer(
          child: Container(
            key: const Key('shelf_lighting_overlay_fairy_lights'),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFFFE59D).withOpacity(0.25),
                  Colors.transparent,
                ],
              ),
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 6, left: 16, right: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    9,
                    (i) => Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFFF3C4),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFCA62).withOpacity(0.85),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      case ShelfLightingStyle.moonlight:
        return IgnorePointer(
          child: Container(
            key: const Key('shelf_lighting_overlay_moonlight'),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF8FB4FF).withOpacity(0.22),
                  const Color(0xFF1A2542).withOpacity(0.18),
                ],
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final woodTheme = ShelfWoodTheme.fromId(woodThemeId);
    final wallTheme = ShelfWallTheme.fromId(wallThemeId);
    final lightingStyle = ShelfLightingStyle.fromId(lightingStyleId);
    final lightingOverlay = _buildLightingOverlay(lightingStyle);
    const topSurfaceDepth = 14.0;
    const fasciaHeight = 18.0;
    const shadowDepth = 10.0;
    const woodStructureHeight = topSurfaceDepth + fasciaHeight + shadowDepth;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: wallColor ?? wallTheme.fallbackColor,
          image: wallTheme.assetPath != null
              ? DecorationImage(
                  image: AssetImage(wallTheme.assetPath!),
                  fit: BoxFit.cover,
                  opacity: 0.85,
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Shelf Content Area (Books & Props rest bottom-aligned on the shelf)
            SizedBox(
              height: shelfHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  isReorderable && onReorder != null
                      ? ReorderableListView(
                          scrollDirection: Axis.horizontal,
                          onReorder: onReorder!,
                          proxyDecorator: (Widget child, int index,
                              Animation<double> animation) {
                            return AnimatedBuilder(
                              animation: animation,
                              builder: (BuildContext context, Widget? _) {
                                final double animValue =
                                    Curves.easeInOut.transform(animation.value);
                                final double scale = 1.0 + (0.05 * animValue);
                                return Transform.scale(
                                  scale: scale,
                                  alignment: Alignment.bottomCenter,
                                  child: Material(
                                    color: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    elevation: 0,
                                    child: child,
                                  ),
                                );
                              },
                            );
                          },
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          children: [
                            for (int i = 0; i < items.length; i++)
                              KeyedSubtree(
                                key: ValueKey(
                                    'shelf_item_${items[i].key ?? '$shelfId-$i'}'),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: items[i],
                                ),
                              ),
                          ],
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: items,
                          ),
                        ),
                  if (lightingOverlay != null)
                    Positioned.fill(child: lightingOverlay),
                ],
              ),
            ),

            // Wooden Shelf Structure (Top Surface, Bevel Fascia, Drop Shadow)
            CustomPaint(
              size: const Size(double.infinity, woodStructureHeight),
              painter: WoodenShelfPainter(
                woodTheme: woodTheme,
                topSurfaceDepth: topSurfaceDepth,
                fasciaHeight: fasciaHeight,
                shadowDepth: shadowDepth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
