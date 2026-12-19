import 'dart:io';
import 'package:flutter/material.dart';

import '../../../../core/constants/book_formats.dart';
import '../../../../core/utils/image_storage_helper.dart';

/// 2.5D Procedural and Custom Book Spine widget.
/// Renders realistic 3D lighting, dynamic width scaling based on page count,
/// format-based heights, and vertical typography.
class BookSpine25DWidget extends StatelessWidget {
  final String id;
  final String title;
  final List<String> authors;
  final int pageCount;
  final String format; // hardcover, paperback, ebook, audiobook
  final int spineColorHex;
  final int spineTextHex;
  final String? customSpineAbsolutePath;
  final String? coverAbsolutePath;
  final String? coverPath;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const BookSpine25DWidget({
    super.key,
    required this.id,
    required this.title,
    this.authors = const [],
    this.pageCount = 250,
    this.format = 'paperback',
    this.spineColorHex = 0xFF2C3E50,
    this.spineTextHex = 0xFFFFFFFF,
    this.customSpineAbsolutePath,
    this.coverAbsolutePath,
    this.coverPath,
    this.onTap,
    this.onLongPress,
  });

  /// Dynamic width formula:
  /// pages.clamp(80, 1200) / 14.0 clamped between 26.0 and 62.0 logical pixels.
  static double calculateSpineWidth(int pageCount) {
    return (pageCount.clamp(80, 1200) / 14.0).clamp(26.0, 62.0);
  }

  /// Height formula based on physical book format.
  static double calculateSpineHeight(String format) {
    return BookFormat.calculateSpineHeight(format);
  }

  /// 3D Cylindrical shadow gradient overlay to simulate spine curve, ridge highlight, and edge shadows.
  static const LinearGradient cylindricalLightingGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: [0.0, 0.08, 0.22, 0.88, 1.0],
    colors: [
      Colors.black38,
      Colors.white24,
      Colors.transparent,
      Colors.black12,
      Colors.black45,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final width = calculateSpineWidth(pageCount);
    final height = calculateSpineHeight(format);
    final spineColor = Color(spineColorHex);
    final textColor = Color(spineTextHex);
    final authorText = authors.isNotEmpty ? authors.first : '';
    final textScaler = MediaQuery.textScalerOf(context);

    final semanticLabel = authorText.isNotEmpty
        ? '$title by $authorText, $format, $pageCount pages'
        : '$title, $format, $pageCount pages';
    final semanticHint = onTap != null && onLongPress != null
        ? 'Double tap to inspect in 3D. Long press for shelf options.'
        : (onTap != null
            ? 'Double tap to inspect in 3D.'
            : (onLongPress != null ? 'Long press for shelf options.' : null));

    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      hint: semanticHint,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: Container(
              width: width,
              height: height,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(2.0),
                  topRight: Radius.circular(2.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    offset: Offset(1.5, 0),
                    blurRadius: 2.0,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(2.0),
                  topRight: Radius.circular(2.0),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Layer 1: Background (Custom Photo or Procedural Color)
                    Builder(
                      builder: (context) {
                        final spineFile = _resolveSpineFile();
                        if (spineFile != null) {
                          return Image.file(
                            spineFile,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildProceduralSpine(
                              spineColor,
                              textColor,
                              authorText,
                              width,
                              textScaler,
                            ),
                          );
                        }
                        return _buildProceduralSpine(
                          spineColor,
                          textColor,
                          authorText,
                          width,
                          textScaler,
                        );
                      },
                    ),

                    // Layer 2: 3D Cylindrical Lighting Shader Overlay
                    Container(
                      decoration: const BoxDecoration(
                        gradient: cylindricalLightingGradient,
                      ),
                    ),

                    // Layer 3: Crease groove near spine hinge
                    Positioned(
                      left: 3.0,
                      top: 0,
                      bottom: 0,
                      width: 1.0,
                      child: Container(
                        color: Colors.black.withOpacity(0.18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  File? _resolveSpineFile() {
    if (customSpineAbsolutePath != null &&
        customSpineAbsolutePath!.trim().isNotEmpty) {
      final direct = File(customSpineAbsolutePath!);
      if (direct.isAbsolute && direct.existsSync()) return direct;
      final abs = ImageStorageHelper.resolvePathSync(customSpineAbsolutePath!);
      if (abs != null) {
        final relF = File(abs);
        if (relF.existsSync()) return relF;
      }
    }
    return null;
  }

  File? _resolveCoverFile() {
    if (coverAbsolutePath != null && coverAbsolutePath!.isNotEmpty) {
      final f = File(coverAbsolutePath!);
      if (f.existsSync()) return f;
    }
    if (coverPath != null && coverPath!.isNotEmpty) {
      final direct = File(coverPath!);
      if (direct.isAbsolute && direct.existsSync()) return direct;
      final abs = ImageStorageHelper.resolvePathSync(coverPath!);
      if (abs != null) {
        final relF = File(abs);
        if (relF.existsSync()) return relF;
      }
    }
    return null;
  }

  Widget _buildProceduralSpine(
    Color spineColor,
    Color textColor,
    String authorText,
    double width,
    TextScaler textScaler,
  ) {
    final coverFile = _resolveCoverFile();
    final authorFontSize = width > 35 ? 9.5 : 8.5;
    final scaledAuthorLineHeight = textScaler.scale(authorFontSize) * 1.3;
    final allowTwoLineAuthor =
        width >= 44.0 && (scaledAuthorLineHeight * 2) <= (width - 6.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base solid color
        Container(color: spineColor),

        // Ambient left-edge slice from original book cover if available
        if (coverFile != null) ...[
          Image.file(
            coverFile,
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          // Ambient tint overlay with spineColor so typography and foil bands remain crisp
          Container(
            color: spineColor.withOpacity(0.72),
          ),
        ],

        // Procedural typography and decorative foil bands
        Column(
          children: [
            // Top Decorative Foil Band
            _buildFoilBand(),
            const SizedBox(height: 8),

            // Vertical Typography
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 4.0, horizontal: 2.0),
                child: RotatedBox(
                  quarterTurns: 1,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Title
                      Flexible(
                        flex: 3,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: width > 35 ? 11.5 : 10.0,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.6),
                                offset: const Offset(1, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Author
                      if (authorText.isNotEmpty)
                        Flexible(
                          flex: 2,
                          child: Text(
                            authorText,
                            maxLines: allowTwoLineAuthor ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: textColor.withOpacity(0.85),
                              fontSize: authorFontSize,
                              fontWeight: FontWeight.w500,
                              fontStyle: FontStyle.italic,
                              letterSpacing: 0.2,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.6),
                                  offset: const Offset(1, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),
            // Bottom Decorative Foil Band
            _buildFoilBand(),
          ],
        ),
      ],
    );
  }

  Widget _buildFoilBand() {
    return Container(
      height: 3.5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFD4AF37).withOpacity(0.6), // Metallic gold
            const Color(0xFFFFF4D0),
            const Color(0xFFD4AF37).withOpacity(0.6),
          ],
        ),
      ),
    );
  }
}
