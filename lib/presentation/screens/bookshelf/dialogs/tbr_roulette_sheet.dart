import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/book_formats.dart';
import '../../../../core/constants/reading_statuses.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/local/database.dart';
import '../../../../domain/models/tbr_roulette.dart';
import '../../../widgets/cover_image_card.dart';
import '../../book_detail/book_detail_screen.dart';

/// Interactive TBR Pick-Next Roulette sheet filterable by mood/keyword,
/// page-count length bracket, format, and shelf.
class TbrRouletteSheet extends ConsumerStatefulWidget {
  final String? initialShelfId;

  const TbrRouletteSheet({
    super.key,
    this.initialShelfId,
  });

  static Future<void> show(
    BuildContext context, {
    String? initialShelfId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => TbrRouletteSheet(initialShelfId: initialShelfId),
    );
  }

  @override
  ConsumerState<TbrRouletteSheet> createState() => _TbrRouletteSheetState();
}

class _TbrRouletteSheetState extends ConsumerState<TbrRouletteSheet> {
  String _selectedFormat = 'all';
  TbrLengthBucket _selectedLength = TbrLengthBucket.any;
  String? _selectedMood;
  String? _selectedShelfId;
  final TextEditingController _keywordCtrl = TextEditingController();
  String? _pickedBookId;
  int _spinCount = 0;

  @override
  void initState() {
    super.initState();
    _selectedShelfId = widget.initialShelfId;
  }

  @override
  void dispose() {
    _keywordCtrl.dispose();
    super.dispose();
  }

  List<TbrCandidateBook> _buildCandidates({
    required List<Book> books,
    required List<Shelf> shelves,
    required List<ShelfItem> shelfItems,
  }) {
    final shelfNameById = {for (final s in shelves) s.id: s.name};
    final shelfIdsByBook = <String, Set<String>>{};
    for (final item in shelfItems) {
      if (item.bookId != null) {
        shelfIdsByBook.putIfAbsent(item.bookId!, () => {}).add(item.shelfId);
      }
    }

    return books.map((book) {
      final bookShelfIds = shelfIdsByBook[book.id] ?? const <String>{};
      final bookShelfNames = bookShelfIds
          .map((id) => shelfNameById[id])
          .whereType<String>()
          .toList();
      return TbrCandidateBook(
        id: book.id,
        title: book.title,
        authors: Formatters.parseAuthors(book.authors),
        pageCount: book.pageCount,
        format: book.format,
        status: book.status,
        description: book.description,
        seriesName: book.seriesName,
        shelfIds: bookShelfIds,
        shelfNames: bookShelfNames,
      );
    }).toList();
  }

  TbrRouletteCriteria get _criteria => TbrRouletteCriteria(
        format: _selectedFormat,
        lengthBucket: _selectedLength,
        mood: _selectedMood,
        customKeyword:
            _keywordCtrl.text.trim().isEmpty ? null : _keywordCtrl.text.trim(),
        shelfId: _selectedShelfId,
        excludeBookId: _pickedBookId,
      );

  @override
  Widget build(BuildContext context) {
    final bookDao = ref.watch(bookDaoProvider);
    final shelfDao = ref.watch(shelfDaoProvider);
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: StreamBuilder<List<Book>>(
            stream: bookDao.watchAllBooks(),
            builder: (context, booksSnap) {
              final books = booksSnap.data ?? const <Book>[];
              return StreamBuilder<List<Shelf>>(
                stream: shelfDao.watchAllShelves(),
                builder: (context, shelvesSnap) {
                  final shelves = shelvesSnap.data ?? const <Shelf>[];
                  return StreamBuilder<List<ShelfItem>>(
                    stream: shelfDao.watchAllShelfItems(),
                    builder: (context, itemsSnap) {
                      final items = itemsSnap.data ?? const <ShelfItem>[];
                      final candidates = _buildCandidates(
                        books: books,
                        shelves: shelves,
                        shelfItems: items,
                      );
                      final matching = TbrRouletteHelper.filterCandidates(
                          candidates, _criteria);
                      final bookById = {for (final b in books) b.id: b};
                      final pickedBook = _pickedBookId != null
                          ? bookById[_pickedBookId]
                          : null;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                    child: Container(
                                      width: 40,
                                      height: 4,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade400,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.casino_outlined,
                                        color: AppColors.primaryBurgundy,
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'TBR Pick-Next Roulette',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryBurgundy
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          '${matching.length} TBR match${matching.length == 1 ? '' : 'es'}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryBurgundy,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  if (pickedBook != null) ...[
                                    _buildPickedResultCard(
                                      context,
                                      book: pickedBook,
                                      bookDao: bookDao,
                                    ),
                                    const SizedBox(height: 14),
                                  ],
                                  const Text(
                                    'Format',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      for (final entry in const [
                                        ('all', 'All'),
                                        ('physical', 'Physical'),
                                        ('ebook', 'eBook'),
                                        ('audiobook', 'Audiobook'),
                                      ])
                                        ChoiceChip(
                                          label: Text(entry.$2),
                                          selected: _selectedFormat == entry.$1,
                                          onSelected: (_) => setState(() {
                                            _selectedFormat = entry.$1;
                                            _pickedBookId = null;
                                          }),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Page Length',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children:
                                        TbrLengthBucket.values.map((bucket) {
                                      return ChoiceChip(
                                        label: Text(bucket.label),
                                        selected: _selectedLength == bucket,
                                        onSelected: (_) => setState(() {
                                          _selectedLength = bucket;
                                          _pickedBookId = null;
                                        }),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Mood & Genre',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      ChoiceChip(
                                        label: const Text('Any Mood'),
                                        selected: _selectedMood == null,
                                        onSelected: (_) => setState(() {
                                          _selectedMood = null;
                                          _pickedBookId = null;
                                        }),
                                      ),
                                      for (final mood
                                          in TbrRouletteHelper.moodPresets.keys)
                                        ChoiceChip(
                                          label: Text(mood),
                                          selected: _selectedMood == mood,
                                          onSelected: (_) => setState(() {
                                            _selectedMood =
                                                _selectedMood == mood
                                                    ? null
                                                    : mood;
                                            _pickedBookId = null;
                                          }),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  if (shelves.isNotEmpty) ...[
                                    Builder(
                                      builder: (context) {
                                        final validShelfId = shelves.any(
                                                (s) => s.id == _selectedShelfId)
                                            ? _selectedShelfId
                                            : null;
                                        return DropdownButtonFormField<String?>(
                                          value: validShelfId,
                                          isExpanded: true,
                                          decoration: const InputDecoration(
                                            labelText: 'Shelf Filter',
                                            border: OutlineInputBorder(),
                                            isDense: true,
                                          ),
                                          items: [
                                            const DropdownMenuItem<String?>(
                                              value: null,
                                              child: Text('All Shelves'),
                                            ),
                                            for (final shelf in shelves)
                                              DropdownMenuItem<String?>(
                                                value: shelf.id,
                                                child: Text(
                                                  shelf.name,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                          ],
                                          onChanged: (val) => setState(() {
                                            _selectedShelfId = val;
                                            _pickedBookId = null;
                                          }),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  TextField(
                                    controller: _keywordCtrl,
                                    decoration: const InputDecoration(
                                      labelText:
                                          'Optional Keyword (tag, trope, author)',
                                      prefixIcon: Icon(Icons.search),
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                    onChanged: (_) => setState(() {
                                      _pickedBookId = null;
                                    }),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.casino_outlined),
                              label: Text(
                                pickedBook == null
                                    ? 'Pick From My TBR'
                                    : 'Spin Again',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBurgundy,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: matching.isEmpty
                                  ? null
                                  : () {
                                      final pick = TbrRouletteHelper.pickNext(
                                        candidates,
                                        _criteria,
                                      );
                                      if (pick != null) {
                                        setState(() {
                                          _pickedBookId = pick.id;
                                          _spinCount++;
                                        });
                                      }
                                    },
                            ),
                          ),
                          if (matching.isEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'No Want-to-Read (TBR) books match these filters right now.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPickedResultCard(
    BuildContext context, {
    required Book book,
    required BookDao bookDao,
  }) {
    final authors = Formatters.parseAuthors(book.authors);
    final formatLabel = BookFormat.fromId(book.format).label;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: Container(
        key: ValueKey('roulette_pick_${book.id}_$_spinCount'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primaryBurgundy.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primaryBurgundy.withOpacity(0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoverImageCard(
                  coverPath: book.coverPath,
                  title: book.title,
                  author: authors.isEmpty ? 'Unknown' : authors.join(', '),
                  spineColorHex: book.spineColorHex,
                  spineTextHex: book.spineTextHex,
                  width: 64,
                  height: 96,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TONIGHT\'S PICK',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: AppColors.primaryBurgundy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        authors.isEmpty ? 'Unknown Author' : authors.join(', '),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(formatLabel),
                          ),
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('${book.pageCount} pp'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('View Details'),
                  onPressed: () {
                    final nav = Navigator.of(context);
                    nav.pop();
                    nav.push(
                      MaterialPageRoute(
                        builder: (_) => BookDetailScreen(bookId: book.id),
                      ),
                    );
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Start Reading'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade700,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    await bookDao.updateBookStatus(
                      book.id,
                      ReadingStatus.reading.id,
                    );
                    if (context.mounted) {
                      final messenger = ScaffoldMessenger.of(context);
                      Navigator.of(context).pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Started reading "${book.title}"!'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
