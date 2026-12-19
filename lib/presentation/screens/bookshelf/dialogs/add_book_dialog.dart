import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/book_formats.dart';
import '../../../../core/constants/reading_statuses.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/color_extractor.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/image_storage_helper.dart';
import '../../../../data/local/database.dart';
import '../../../../data/services/lending_reminder_service.dart';
import '../../../../data/services/shelf_widget_service.dart';
import '../../book_search/book_search_screen.dart';
import '../../scanner/barcode_scanner_screen.dart';

/// Modal dialog for manually creating and placing a new book on a shelf.
class AddBookDialog extends StatefulWidget {
  final ShelfDao shelfDao;
  final BookDao bookDao;

  const AddBookDialog({
    super.key,
    required this.shelfDao,
    required this.bookDao,
  });

  static Future<void> show(
      BuildContext context, ShelfDao shelfDao, BookDao bookDao) async {
    final shelves = await shelfDao.getAllShelves();
    if (shelves.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please create a shelf first!')),
        );
      }
      return;
    }

    if (context.mounted) {
      await showDialog(
        context: context,
        builder: (context) => AddBookDialog(
          shelfDao: shelfDao,
          bookDao: bookDao,
        ),
      );
    }
  }

  @override
  State<AddBookDialog> createState() => _AddBookDialogState();
}

class _AddBookDialogState extends State<AddBookDialog> {
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _pageCtrl = TextEditingController(text: '300');
  final _totalDurationCtrl = TextEditingController(text: '08:00');
  final _borrowerCtrl = TextEditingController();
  final _remindDaysCtrl = TextEditingController(text: '14');
  final _seriesNameCtrl = TextEditingController();
  final _seriesIdxCtrl = TextEditingController();

  String _format = BookFormat.paperback.id;
  String _status = ReadingStatus.tbr.id;
  String? _selectedShelfId;
  String? _pickedPdfPath;
  String? _pdfFileName;
  String? _pickedAudioPath;
  String? _audioFileName;
  List<Shelf> _shelves = [];
  bool _isLoading = true;
  static const _uuid = Uuid();

  @override
  void initState() {
    super.initState();
    _loadShelves();
  }

  Future<void> _loadShelves() async {
    final list = await widget.shelfDao.getAllShelves();
    if (mounted) {
      setState(() {
        _shelves = list;
        if (list.isNotEmpty) {
          _selectedShelfId = list.first.id;
        }
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _pageCtrl.dispose();
    _totalDurationCtrl.dispose();
    _borrowerCtrl.dispose();
    _remindDaysCtrl.dispose();
    _seriesNameCtrl.dispose();
    _seriesIdxCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final author = _authorCtrl.text.trim();
    if (title.isEmpty || _selectedShelfId == null) return;

    final authorsList = [author.isNotEmpty ? author : 'Unknown Author'];
    final existing = await widget.bookDao.findDuplicateBook(
      title: title,
      authors: authorsList,
    );
    if (existing != null && mounted) {
      final addAnyway = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Duplicate Book Detected'),
          content: Text(
            '"${existing.title}" is already in your library. Add another copy anyway?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Add Anyway'),
            ),
          ],
        ),
      );
      if (addAnyway != true) return;
    }

    final bookId = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    final spineColors = ColorExtractor.generateFromTitle(title);
    final isAudiobook = _format == BookFormat.audiobook.id;
    final pages =
        isAudiobook ? 250 : (int.tryParse(_pageCtrl.text.trim()) ?? 250);
    final totalDurationMinutes =
        isAudiobook ? Formatters.parseHhMm(_totalDurationCtrl.text) : null;
    final isLent = _status == ReadingStatus.lent.id;
    final borrower = isLent && _borrowerCtrl.text.trim().isNotEmpty
        ? _borrowerCtrl.text.trim()
        : null;
    final remindDays =
        isLent ? int.tryParse(_remindDaysCtrl.text.trim()) : null;
    final seriesIdx = double.tryParse(_seriesIdxCtrl.text.trim());

    // 1. Insert Book
    await widget.bookDao.insertBook(
      BooksCompanion.insert(
        id: bookId,
        title: title,
        subtitle: drift.Value(borrower),
        authors: jsonEncode([author.isNotEmpty ? author : 'Unknown Author']),
        pageCount: drift.Value(pages),
        format: drift.Value(_format),
        status: _status,
        finishedAt:
            _status == 'finished' ? drift.Value(now) : const drift.Value(null),
        seriesName: drift.Value(
          _seriesNameCtrl.text.trim().isNotEmpty
              ? _seriesNameCtrl.text.trim()
              : null,
        ),
        seriesIndex: drift.Value(seriesIdx),
        pdfPath: drift.Value(_pickedPdfPath),
        audioPath: drift.Value(_pickedAudioPath),
        lastReadPage: const drift.Value(1),
        totalDurationMinutes: drift.Value(totalDurationMinutes),
        listenedDurationMinutes:
            isAudiobook ? const drift.Value(0) : const drift.Value(null),
        lentAt: isLent ? drift.Value(now) : const drift.Value(null),
        remindAfterDays: drift.Value(remindDays),
        spineColorHex: spineColors.spineColorHex,
        spineTextHex: spineColors.spineTextHex,
        createdAt: now,
        updatedAt: now,
      ),
    );

    if (isLent && remindDays != null && remindDays > 0) {
      try {
        final inserted = await widget.bookDao.getBookById(bookId);
        if (inserted != null) {
          await LendingReminderService().syncForBook(inserted);
        }
      } catch (_) {}
    }

    // 2. Insert ShelfItem
    final existingItems =
        await widget.shelfDao.getItemsForShelf(_selectedShelfId!);
    await widget.shelfDao.insertShelfItem(
      ShelfItemsCompanion.insert(
        id: _uuid.v4(),
        shelfId: _selectedShelfId!,
        itemType: 'book',
        bookId: drift.Value(bookId),
        positionIndex: existingItems.length,
      ),
    );

    ShelfWidgetService(shelfDao: widget.shelfDao).updateWidget();

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AlertDialog(
        content: SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.0)),
      titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
      contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
      actionsPadding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryBurgundy.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.auto_stories,
                color: AppColors.primaryBurgundy, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            'Add Book to Shelf',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Quick Launch Row for 1-Tap Barcode & Online Discovery
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BarcodeScannerScreen(
                              initialShelfId: _selectedShelfId),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.purple.shade200.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.qr_code_scanner,
                              size: 18, color: Colors.purple.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Scan Barcode',
                              style: TextStyle(
                                color: Colors.purple.shade800,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookSearchScreen(
                              initialShelfId: _selectedShelfId),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBurgundy.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.primaryBurgundy.withOpacity(0.18)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search,
                              size: 18, color: AppColors.primaryBurgundy),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Search Online / Free Books',
                              style: TextStyle(
                                color: AppColors.primaryBurgundy,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: Divider(color: Colors.grey.shade300, height: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'or enter manually',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Expanded(
                    child: Divider(color: Colors.grey.shade300, height: 1)),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Book Title *'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _authorCtrl,
              decoration: const InputDecoration(labelText: 'Author *'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: _format == BookFormat.audiobook.id
                      ? TextField(
                          controller: _totalDurationCtrl,
                          keyboardType: TextInputType.datetime,
                          decoration: const InputDecoration(
                            labelText: 'Duration (hh:mm)',
                            hintText: '08:30',
                          ),
                        )
                      : TextField(
                          controller: _pageCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Page Count'),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _format,
                    decoration: const InputDecoration(labelText: 'Format'),
                    items: BookFormat.values
                        .map((f) =>
                            DropdownMenuItem(value: f.id, child: Text(f.label)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _format = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _seriesNameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Series (optional)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: _seriesIdxCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Vol # (e.g. 1.5)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    ),
                    items: ReadingStatus.values
                        .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              s.label,
                              style: const TextStyle(
                                  fontSize: 13, fontFamily: 'Roboto'),
                              overflow: TextOverflow.ellipsis,
                            )))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _status = val);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _selectedShelfId,
                    decoration: const InputDecoration(
                      labelText: 'Target Shelf',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    ),
                    items: _shelves
                        .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              s.name,
                              style: const TextStyle(
                                  fontSize: 13, fontFamily: 'Roboto'),
                              overflow: TextOverflow.ellipsis,
                            )))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedShelfId = val);
                    },
                  ),
                ),
              ],
            ),
            if (_status == ReadingStatus.lent.id) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _borrowerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Lent to (Borrower)',
                        hintText: 'e.g. Alex',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      controller: _remindDaysCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Remind (days)',
                        hintText: '14',
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            if (_format == BookFormat.audiobook.id)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  side: BorderSide(
                    color: _pickedAudioPath != null
                        ? Colors.green.shade600
                        : Colors.black.withOpacity(0.12),
                  ),
                  backgroundColor:
                      _pickedAudioPath != null ? Colors.green.shade50 : null,
                ),
                icon: Icon(
                  _pickedAudioPath != null
                      ? Icons.audiotrack
                      : Icons.library_music_outlined,
                  size: 18,
                  color:
                      _pickedAudioPath != null ? Colors.green.shade700 : null,
                ),
                label: Text(
                  _audioFileName != null
                      ? 'Audio: $_audioFileName'
                      : 'Attach Audiobook File (MP3 / M4B)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                        _pickedAudioPath != null ? Colors.green.shade800 : null,
                  ),
                ),
                onPressed: () async {
                  final storage = ImageStorageHelper();
                  final path = await storage.pickAndSaveAudiobook();
                  if (path != null && mounted) {
                    setState(() {
                      _pickedAudioPath = path;
                      _audioFileName = path.split('/').last;
                      _format = BookFormat.audiobook.id;
                    });
                  }
                },
              )
            else
              // Upload PDF / EPUB Option
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  side: BorderSide(
                    color: _pickedPdfPath != null
                        ? Colors.green.shade600
                        : Colors.black.withOpacity(0.12),
                  ),
                  backgroundColor:
                      _pickedPdfPath != null ? Colors.green.shade50 : null,
                ),
                icon: Icon(
                  _pickedPdfPath != null
                      ? Icons.picture_as_pdf
                      : Icons.upload_file,
                  size: 18,
                  color: _pickedPdfPath != null ? Colors.green.shade700 : null,
                ),
                label: Text(
                  _pdfFileName != null
                      ? 'PDF: $_pdfFileName'
                      : 'Attach PDF File (eBook)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                        _pickedPdfPath != null ? Colors.green.shade800 : null,
                  ),
                ),
                onPressed: () async {
                  final storage = ImageStorageHelper();
                  final path = await storage.pickAndSavePdf();
                  if (path != null && mounted) {
                    setState(() {
                      _pickedPdfPath = path;
                      _pdfFileName = path.split('/').last;
                      _format = BookFormat.ebook.id;
                    });
                  }
                },
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey.shade700,
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBurgundy,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Add Book'),
        ),
      ],
    );
  }
}
