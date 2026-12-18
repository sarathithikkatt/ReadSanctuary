import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../data/local/database.dart';
import '../../../widgets/cover_image_card.dart';

/// Visual theme styles for [MonthlyWrapUpCard].
enum WrapUpThemeStyle {
  classicCream(
    id: 'classic_cream',
    label: 'Classic Cream',
    isPro: false,
    backgroundColor: Color(0xFFFDF8F1),
    cardSurfaceColor: Color(0xFFF3EBDF),
    primaryTextColor: Color(0xFF231815),
    secondaryTextColor: Color(0xFF6B5B53),
    accentColor: Color(0xFF6B1D2F),
    borderColor: Color(0xFFE3D5C5),
  ),
  midnightAcademia(
    id: 'midnight_academia',
    label: 'Midnight Academia',
    isPro: true,
    backgroundColor: Color(0xFF161D1A),
    cardSurfaceColor: Color(0xFF222D28),
    primaryTextColor: Color(0xFFF4EFE6),
    secondaryTextColor: Color(0xFFB5C2B7),
    accentColor: Color(0xFFD4A857),
    borderColor: Color(0xFF33433C),
  ),
  gildedLibrary(
    id: 'gilded_library',
    label: 'Gilded Library',
    isPro: true,
    backgroundColor: Color(0xFF2B1218),
    cardSurfaceColor: Color(0xFF3C1A23),
    primaryTextColor: Color(0xFFFFF8EC),
    secondaryTextColor: Color(0xFFE3C9A8),
    accentColor: Color(0xFFF0C15A),
    borderColor: Color(0xFF632D3B),
  );

  final String id;
  final String label;
  final bool isPro;
  final Color backgroundColor;
  final Color cardSurfaceColor;
  final Color primaryTextColor;
  final Color secondaryTextColor;
  final Color accentColor;
  final Color borderColor;

  const WrapUpThemeStyle({
    required this.id,
    required this.label,
    required this.isPro,
    required this.backgroundColor,
    required this.cardSurfaceColor,
    required this.primaryTextColor,
    required this.secondaryTextColor,
    required this.accentColor,
    required this.borderColor,
  });
}

/// Supported social share aspect ratios for [MonthlyWrapUpCard].
enum WrapUpAspectRatio {
  portrait4x5('4:5 Post', 4 / 5),
  story9x16('9:16 Story', 9 / 16);

  final String label;
  final double ratio;

  const WrapUpAspectRatio(this.label, this.ratio);
}

/// Shareable monthly/yearly reading wrap-up summary card rendered in `4:5` or `9:16`
/// aspect ratio, cleanly capping book cover tiles at 6 to prevent layout overflow.
class MonthlyWrapUpCard extends StatelessWidget {
  static const int maxCoverTiles = 6;

  final String periodLabel;
  final List<Book> finishedBooks;
  final int totalPagesRead;
  final int totalMinutesRead;
  final int currentStreak;
  final WrapUpThemeStyle themeStyle;
  final WrapUpAspectRatio aspectRatio;

  const MonthlyWrapUpCard({
    super.key,
    required this.periodLabel,
    required this.finishedBooks,
    this.totalPagesRead = 0,
    this.totalMinutesRead = 0,
    this.currentStreak = 0,
    this.themeStyle = WrapUpThemeStyle.classicCream,
    this.aspectRatio = WrapUpAspectRatio.portrait4x5,
  });

  @override
  Widget build(BuildContext context) {
    final displayedBooks = finishedBooks.take(maxCoverTiles).toList();
    final extraCount = finishedBooks.length > maxCoverTiles
        ? finishedBooks.length - maxCoverTiles
        : 0;
    final hours = (totalMinutesRead / 60).toStringAsFixed(1);

    return AspectRatio(
      aspectRatio: aspectRatio.ratio,
      child: Container(
        decoration: BoxDecoration(
          color: themeStyle.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: themeStyle.borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'READSANCTUARY WRAP-UP',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: themeStyle.accentColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        periodLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: themeStyle.primaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: themeStyle.accentColor.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${finishedBooks.length} ${finishedBooks.length == 1 ? 'Book' : 'Books'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: themeStyle.accentColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Metrics Strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: themeStyle.cardSurfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: themeStyle.borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MetricItem(
                    label: 'Pages',
                    value: '$totalPagesRead',
                    themeStyle: themeStyle,
                  ),
                  _MetricItem(
                    label: 'Hours',
                    value: '${hours}h',
                    themeStyle: themeStyle,
                  ),
                  _MetricItem(
                    label: 'Streak',
                    value: '${currentStreak}d',
                    themeStyle: themeStyle,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Cover Grid (capped cleanly at 6 tiles)
            Expanded(
              child: displayedBooks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_stories_outlined,
                            size: 40,
                            color: themeStyle.secondaryTextColor
                                .withOpacity(0.6),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No finished books logged for this period yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: themeStyle.secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        const crossAxisCount = 3;
                        const rows = 2;
                        const spacing = 8.0;
                        final cellWidth = (constraints.maxWidth -
                                spacing * (crossAxisCount - 1)) /
                            crossAxisCount;
                        final cellHeight =
                            (constraints.maxHeight - spacing * (rows - 1)) /
                                rows;
                        final childAspect = cellHeight > 0
                            ? (cellWidth / cellHeight).clamp(0.45, 0.9)
                            : 0.68;

                        return GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: false,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: spacing,
                            mainAxisSpacing: spacing,
                            childAspectRatio: childAspect,
                          ),
                          itemCount: displayedBooks.length,
                          itemBuilder: (context, index) {
                            final book = displayedBooks[index];
                            return KeyedSubtree(
                              key: ValueKey('wrap_up_tile_${book.id}'),
                              child: CoverImageCard(
                                coverPath: book.coverPath,
                                title: book.title,
                                author: Formatters.formatAuthors(book.authors),
                                spineColorHex: book.spineColorHex,
                                spineTextHex: book.spineTextHex,
                                width: double.infinity,
                                height: double.infinity,
                                borderRadius: 8,
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),

            const SizedBox(height: 10),
            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    extraCount > 0
                        ? '+$extraCount more finished'
                        : 'Local-First Reading Journal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: themeStyle.secondaryTextColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  fit: FlexFit.loose,
                  child: Text(
                    'ReadSanctuary',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: themeStyle.accentColor,
                    ),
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

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final WrapUpThemeStyle themeStyle;

  const _MetricItem({
    required this.label,
    required this.value,
    required this.themeStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: themeStyle.primaryTextColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: themeStyle.secondaryTextColor,
          ),
        ),
      ],
    );
  }
}
