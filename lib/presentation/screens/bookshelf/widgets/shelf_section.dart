import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/shelf_props.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/local/database.dart';
import '../../../../data/services/custom_props_service.dart';
import '../../../../data/services/revenuecat_service.dart';
import '../../../../data/services/shelf_widget_service.dart';
import '../../book_detail/book_detail_screen.dart';
import '../dialogs/prop_selection_sheet.dart';
import '../dialogs/shelf_theme_dialogs.dart';
import 'book_cover_tilt_widget.dart';
import 'book_spine_25d_widget.dart';
import 'interactive_3d_book_viewer.dart';
import 'shelf_prop_widget.dart';
import 'wooden_shelf_row.dart';

/// Renders a single bookshelf section:
/// Header title with overflow actions, followed by the 2.5D wooden shelf row.
class ShelfSection extends ConsumerStatefulWidget {
  final Shelf shelf;
  final ShelfDao shelfDao;
  final BookDao bookDao;
  final bool isReorderable;

  const ShelfSection({
    super.key,
    required this.shelf,
    required this.shelfDao,
    required this.bookDao,
    required this.isReorderable,
  });

  @override
  ConsumerState<ShelfSection> createState() => _ShelfSectionState();
}

class _ShelfSectionState extends ConsumerState<ShelfSection> {
  late final Stream<List<ShelfItemWithBook>> _itemsStream;
  String _lightingStyleId = 'none';

  @override
  void initState() {
    super.initState();
    // High-performance joined stream (eliminates N+1 database queries)
    _itemsStream = widget.shelfDao.watchItemsWithBooksForShelf(widget.shelf.id);
    _loadShelfLighting();
  }

  Future<void> _loadShelfLighting() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('shelf_lighting_${widget.shelf.id}');
      if (saved != null && mounted) {
        setState(() => _lightingStyleId = saved);
      }
    } catch (_) {}
  }

  Future<void> _saveShelfLighting(String styleId) async {
    setState(() => _lightingStyleId = styleId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('shelf_lighting_${widget.shelf.id}', styleId);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ShelfItemWithBook>>(
      stream: _itemsStream,
      builder: (context, snapshot) {
        final allItems = snapshot.data ?? [];
        final displayableItems = allItems
            .where((entry) =>
                entry.item.itemType == 'prop' ||
                entry.item.itemType == 'gap' ||
                entry.book != null)
            .toList();
        final bookCount = allItems.where((e) => e.book != null).length;
        final itemWidgets = _buildShelfWidgets(context, displayableItems);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildShelfHeader(context, bookCount),
            WoodenShelfRow(
              shelfId: widget.shelf.id,
              shelfName: widget.shelf.name,
              woodThemeId: widget.shelf.woodThemeId,
              wallThemeId: widget.shelf.wallThemeId,
              lightingStyleId: _lightingStyleId,
              items: itemWidgets,
              isReorderable: widget.isReorderable,
              onReorder: (oldIdx, newIdx) =>
                  _handleReorder(displayableItems, oldIdx, newIdx),
            ),
          ],
        );
      },
    );
  }

  Widget _buildShelfHeader(BuildContext context, int bookCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 18.0, 8.0, 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.shelf.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF222222),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBurgundy.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Text(
                    '$bookCount ${bookCount == 1 ? 'book' : 'books'}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBurgundy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz, color: Color(0xFF555555)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (action) => _handleShelfAction(context, action),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'pin_widget',
                child: ListTile(
                  leading: Icon(Icons.widgets_outlined),
                  title: Text('Pin to Home Widget'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'add_prop',
                child: ListTile(
                  leading: Icon(Icons.eco_outlined),
                  title: Text('Add Prop / Spacer'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'wood_theme',
                child: ListTile(
                  leading: Icon(Icons.palette_outlined),
                  title: Text('Change Wood Style'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'wall_theme',
                child: ListTile(
                  leading: Icon(Icons.wallpaper_outlined),
                  title: Text('Change Background Theme'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'shelf_lighting',
                child: ListTile(
                  leading: Icon(Icons.lightbulb_outline),
                  title: Text('Shelf Lighting'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline, color: Colors.red),
                  title:
                      Text('Delete Shelf', style: TextStyle(color: Colors.red)),
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildShelfWidgets(
      BuildContext context, List<ShelfItemWithBook> items) {
    final widgets = <Widget>[];

    for (final entry in items) {
      final item = entry.item;
      final book = entry.book;

      if (item.itemType == 'prop' && item.propAssetId != null) {
        widgets.add(ShelfPropWidget(
          key: ValueKey(item.id),
          propAssetId: item.propAssetId!,
          onTap: widget.isReorderable
              ? null
              : () => _showPropOptions(context, item),
          onLongPress: widget.isReorderable
              ? null
              : () => _showPropOptions(context, item),
        ));
      } else if (item.itemType == 'gap') {
        widgets.add(ShelfPropWidget(
          key: ValueKey(item.id),
          propAssetId: 'gap',
          onTap: widget.isReorderable
              ? null
              : () => _showPropOptions(context, item),
          onLongPress: widget.isReorderable
              ? null
              : () => _showPropOptions(context, item),
        ));
      } else if (book != null) {
        void openDetail() {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BookDetailScreen(bookId: book.id),
            ),
          );
        }

        void open3dInspect() {
          Interactive3dBookViewer.show(context, book: book);
        }

        final authorsList = Formatters.parseAuthors(book.authors);
        if (item.displayMode == 'spine') {
          widgets.add(BookSpine25DWidget(
            key: ValueKey(item.id),
            id: book.id,
            title: book.title,
            authors: authorsList,
            pageCount: book.pageCount,
            format: book.format,
            spineColorHex: book.spineColorHex,
            spineTextHex: book.spineTextHex,
            customSpineAbsolutePath: book.customSpinePath,
            coverPath: book.coverPath,
            onTap: widget.isReorderable ? null : openDetail,
            onLongPress: widget.isReorderable ? null : open3dInspect,
          ));
        } else {
          widgets.add(BookCoverTiltWidget(
            key: ValueKey(item.id),
            id: book.id,
            title: book.title,
            authors: authorsList,
            coverUrl: book.coverPath,
            spineColorHex: book.spineColorHex,
            spineTextHex: book.spineTextHex,
            displayMode: item.displayMode,
            onTap: widget.isReorderable ? null : openDetail,
            onLongPress: widget.isReorderable ? null : open3dInspect,
          ));
        }
      }
    }

    return widgets;
  }

  Future<void> _handleReorder(
      List<ShelfItemWithBook> items, int oldIdx, int newIdx) async {
    if (oldIdx < newIdx) newIdx -= 1;
    if (oldIdx == newIdx) return;
    final itemIds = items.map((e) => e.item.id).toList();
    if (oldIdx < 0 || oldIdx >= itemIds.length) return;
    newIdx = newIdx.clamp(0, itemIds.length - 1);
    final moved = itemIds.removeAt(oldIdx);
    itemIds.insert(newIdx, moved);
    await widget.shelfDao.reorderShelfItems(widget.shelf.id, itemIds);
    ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();
  }

  Future<void> _showPropOptions(BuildContext context, ShelfItem item) async {
    String title = 'Shelf Decoration';
    if (item.itemType == 'gap') {
      title = 'Spacer Gap';
    } else if (item.propAssetId != null) {
      if (item.propAssetId!.startsWith('custom:') ||
          item.propAssetId!.startsWith('custom_')) {
        final cleanId = item.propAssetId!.replaceFirst('custom:', '');
        title = CustomPropsNotifier.getCached(cleanId)?.name ?? 'Custom Prop';
      } else {
        title = ShelfPropItem.findById(item.propAssetId!)?.title ??
            'Decorative Prop';
      }
    }

    final allShelves = await widget.shelfDao.getAllShelves();
    final otherShelves =
        allShelves.where((s) => s.id != widget.shelf.id).toList();

    if (!context.mounted) return;

    final action = await showModalBottomSheet<dynamic>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 8.0),
                child: Row(
                  children: [
                    if (item.propAssetId != null)
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: ShelfPropWidget(propAssetId: item.propAssetId!),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'Placed on "${widget.shelf.name}"',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              if (otherShelves.isNotEmpty) ...[
                ListTile(
                  leading: const Icon(Icons.drive_file_move_outlined,
                      color: AppColors.primaryBurgundy),
                  title: const Text('Move to Another Shelf',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text(
                      'Transfer this decoration to another collection'),
                  onTap: () => Navigator.of(ctx).pop('move'),
                ),
                const Divider(),
              ],
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove from Shelf',
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.w600)),
                subtitle: const Text('Clears this item from the current shelf'),
                onTap: () => Navigator.of(ctx).pop('delete'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!context.mounted) return;

    if (action == 'move') {
      final targetShelf = await showDialog<Shelf>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: Text('Move "$title"'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: otherShelves.length,
              itemBuilder: (ctx, index) {
                final target = otherShelves[index];
                return ListTile(
                  leading: const Icon(Icons.shelves,
                      color: AppColors.primaryBurgundy),
                  title: Text(target.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () => Navigator.of(dialogCtx).pop(target),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(null),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );

      if (targetShelf != null && context.mounted) {
        await widget.shelfDao.moveShelfItem(item.id, targetShelf.id);
        ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Moved "$title" to "${targetShelf.name}"'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } else if (action == true || action == 'delete') {
      await widget.shelfDao.deleteShelfItem(item.id);
      ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Removed "$title" from "${widget.shelf.name}"'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _handleShelfAction(BuildContext context, String action) async {
    switch (action) {
      case 'pin_widget':
        final service = ShelfWidgetService(shelfDao: widget.shelfDao);
        await service.setSelectedShelfId(widget.shelf.id);
        await service.updateWidget(targetShelf: widget.shelf);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Pinned "${widget.shelf.name}" to Home Screen Widget!'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        break;
      case 'add_prop':
        final isProForProp = ref.read(isProUserProvider);
        await PropSelectionSheet.show(
          context,
          widget.shelf.id,
          widget.shelfDao,
          isProUser: isProForProp,
        );
        ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();
        break;
      case 'wood_theme':
        await ShelfThemeDialogs.showWoodThemeDialog(
          context: context,
          shelf: widget.shelf,
          shelfDao: widget.shelfDao,
        );
        ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();
        break;
      case 'wall_theme':
        final isProForWall = ref.read(isProUserProvider);
        await ShelfThemeDialogs.showWallThemeDialog(
          context: context,
          shelf: widget.shelf,
          shelfDao: widget.shelfDao,
          isProUser: isProForWall,
        );
        ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();
        break;
      case 'shelf_lighting':
        final isProForLight = ref.read(isProUserProvider);
        final selected = await ShelfThemeDialogs.showShelfLightingDialog(
          context: context,
          currentLightingId: _lightingStyleId,
          isProUser: isProForLight,
        );
        if (selected != null) {
          await _saveShelfLighting(selected);
        }
        break;
      case 'delete':
        await ShelfThemeDialogs.showDeleteShelfDialog(
          context: context,
          shelf: widget.shelf,
          shelfDao: widget.shelfDao,
        );
        ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();
        break;
    }
  }
}
