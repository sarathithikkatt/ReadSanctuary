import 'dart:async';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/reading_statuses.dart';
import '../../../core/utils/image_storage_helper.dart';
import '../../../data/local/database.dart';
import '../../../data/services/epub_service.dart';
import '../../widgets/text_prompt_dialog.dart';
import 'epub_highlight_helper.dart';
import 'epub_progress_helper.dart';

enum EpubThemeMode {
  light(
    label: 'Light',
    backgroundColor: Color(0xFFFAF9F6),
    textColor: Color(0xFF1C1B1F),
    appBarColor: Color(0xFFF0EFEA),
  ),
  sepia(
    label: 'Sepia',
    backgroundColor: Color(0xFFF8F1E3),
    textColor: Color(0xFF3D2F1D),
    appBarColor: Color(0xFFEEDEC5),
  ),
  night(
    label: 'Night',
    backgroundColor: Color(0xFF18181B),
    textColor: Color(0xFFE4E4E7),
    appBarColor: Color(0xFF27272A),
  );

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color appBarColor;

  const EpubThemeMode({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.appBarColor,
  });
}

/// In-app EPUB reader supporting reflowable text, customizable font sizing,
/// serif/sans typography, light/sepia/night themes, chapter jumping, and reading session logging.
class EpubReaderScreen extends ConsumerStatefulWidget {
  final Book book;

  const EpubReaderScreen({
    super.key,
    required this.book,
  });

  @override
  ConsumerState<EpubReaderScreen> createState() => _EpubReaderScreenState();
}

class _EpubReaderScreenState extends ConsumerState<EpubReaderScreen>
    with WidgetsBindingObserver {
  static const _uuid = Uuid();

  late Book _currentBook;
  EpubBook? _epubBook;
  bool _isLoading = true;
  String? _errorMessage;

  int _currentChapterIndex = 0; // 0-based
  int _initialChapterIndex = 0;
  int _currentParagraphIndex = 0; // 0-based within current chapter
  int _sessionStartTime = 0;

  double _fontSize = 17.0;
  String _fontFamily = 'Serif'; // 'Serif', 'Accessible', 'Sans', 'Monospace'
  EpubThemeMode _themeMode = EpubThemeMode.sepia;

  late PageController _pageController;
  final Map<int, ScrollController> _scrollControllers = {};
  final Map<int, GlobalKey> _chapterViewportKeys = {};
  final Map<int, Map<int, GlobalKey>> _paragraphKeys = {};
  final Map<String, List<TapGestureRecognizer>> _paragraphHighlightRecognizers =
      {};
  String? _selectedText;
  BookDao? _cachedBookDao;
  SessionDao? _cachedSessionDao;

  List<BookNote> _bookmarks = [];
  List<BookNote> _quotes = [];

  @override
  void initState() {
    super.initState();
    _currentBook = widget.book;
    WidgetsBinding.instance.addObserver(this);
    _sessionStartTime = DateTime.now().millisecondsSinceEpoch;
    final restored = EpubProgressHelper.restorePosition(_currentBook);
    _currentChapterIndex = restored.chapterIndex;
    _initialChapterIndex = _currentChapterIndex;
    _currentParagraphIndex = restored.paragraphIndex;
    _pageController = PageController(initialPage: 0);
    try {
      _cachedBookDao = ref.read(bookDaoProvider);
      _cachedSessionDao = ref.read(sessionDaoProvider);
    } catch (_) {}

    _loadPreferences();
    _loadEpub();
    _loadBookmarks();
    _loadQuotes();
  }

  ScrollController _controllerForChapter(int chapterIdx) {
    return _scrollControllers.putIfAbsent(chapterIdx, () => ScrollController());
  }

  GlobalKey _viewportKeyForChapter(int chapterIdx) {
    return _chapterViewportKeys.putIfAbsent(chapterIdx, () => GlobalKey());
  }

  GlobalKey _paragraphKey(int chapterIdx, int paragraphIdx) {
    final map = _paragraphKeys.putIfAbsent(chapterIdx, () => {});
    return map.putIfAbsent(paragraphIdx, () => GlobalKey());
  }

  void _updateTopVisibleParagraph(int chapterIdx) {
    if (chapterIdx != _currentChapterIndex) return;
    final keys = _paragraphKeys[chapterIdx];
    if (keys == null || keys.isEmpty) return;

    double viewportTopY = 0.0;
    final vpCtx = _chapterViewportKeys[chapterIdx]?.currentContext;
    if (vpCtx != null) {
      final ro = vpCtx.findRenderObject();
      if (ro is RenderBox && ro.hasSize) {
        viewportTopY = ro.localToGlobal(Offset.zero).dy;
      }
    }

    final topIdx = EpubProgressHelper.computeTopVisibleParagraphIndex(
      paragraphKeys: keys,
      viewportTopY: viewportTopY,
      fallbackIndex: _currentParagraphIndex,
    );
    _currentParagraphIndex = topIdx;
  }

  BookDao get _bookDao => _cachedBookDao ??= ref.read<BookDao>(bookDaoProvider);
  SessionDao get _sessionDao =>
      _cachedSessionDao ??= ref.read<SessionDao>(sessionDaoProvider);

  Future<void> _persistCurrentPosition() async {
    if (_epubBook == null) return;
    final bookDao = _cachedBookDao;
    if (bookDao == null) return;
    try {
      await EpubProgressHelper.persistPosition(
        bookDao,
        bookId: widget.book.id,
        chapterIndex: _currentChapterIndex,
        paragraphIndex: _currentParagraphIndex,
      );
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(_persistCurrentPosition());
    }
  }

  Future<void> _loadBookmarks() async {
    try {
      final bms = await _sessionDao.getBookmarksForBook(widget.book.id);
      if (mounted) {
        setState(() {
          _bookmarks = bms;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadQuotes() async {
    try {
      final quotes = await _sessionDao.getQuotesForBook(widget.book.id);
      if (mounted) {
        setState(() {
          _quotes = quotes;
        });
      }
    } catch (_) {}
  }

  void _disposeHighlightRecognizers() {
    for (final list in _paragraphHighlightRecognizers.values) {
      for (final rec in list) {
        rec.dispose();
      }
    }
    _paragraphHighlightRecognizers.clear();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeHighlightRecognizers();
    // _recordReadingSession persists position when duration < 5s, avoiding
    // concurrent updateBook writes during dispose.
    _recordReadingSession();
    _pageController.dispose();
    for (final ctrl in _scrollControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fontSize = prefs.getDouble('epub_font_size') ?? 17.0;
      _fontFamily = prefs.getString('epub_font_family') ?? 'Serif';
      final themeIndex = prefs.getInt('epub_theme_mode') ?? 1; // default sepia
      if (themeIndex >= 0 && themeIndex < EpubThemeMode.values.length) {
        _themeMode = EpubThemeMode.values[themeIndex];
      }
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('epub_font_size', _fontSize);
    await prefs.setString('epub_font_family', _fontFamily);
    await prefs.setInt('epub_theme_mode', _themeMode.index);
  }

  Future<void> _loadEpub() async {
    final relPath = widget.book.pdfPath;
    if (relPath == null || relPath.isEmpty) {
      if (mounted) {
        setState(() {
          _errorMessage = 'No EPUB eBook file is attached to this book.';
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final storage = ref.read(imageStorageHelperProvider);
      final file = await storage.getFile(relPath);
      if (!await file.exists()) {
        if (mounted) {
          setState(() {
            _errorMessage =
                'The EPUB file could not be found in local storage.';
            _isLoading = false;
          });
        }
        return;
      }

      final bytes = await file.readAsBytes();
      final epubService = ref.read(epubServiceProvider);
      final book = await epubService.parseEpubBytes(bytes);

      if (!mounted) return;

      // Ensure chapter index is within bounds
      if (_currentChapterIndex >= book.chapters.length) {
        _currentChapterIndex = 0;
        _currentParagraphIndex = 0;
      }

      setState(() {
        _epubBook = book;
        _isLoading = false;
      });

      // Jump to last read chapter and restore paragraph scroll offset if needed
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_currentChapterIndex > 0 && _pageController.hasClients) {
          _pageController.jumpToPage(_currentChapterIndex);
        }
        if (_currentParagraphIndex > 0) {
          _restoreParagraphScroll(_currentChapterIndex, _currentParagraphIndex);
        }
      });

      // Automatically update status to reading if it was TBR
      if (_currentBook.status == ReadingStatus.tbr.id) {
        try {
          final promoted = _currentBook.copyWith(
            status: ReadingStatus.reading.id,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          );
          await _bookDao.updateBook(promoted);
          _currentBook = promoted;
        } catch (_) {}
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error loading EPUB eBook: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _restoreParagraphScroll(int chapterIdx, int targetParagraphIdx) {
    final chapter = _epubBook?.chapters[chapterIdx];
    if (chapter == null || chapter.paragraphs.isEmpty) return;
    final clampedIdx =
        targetParagraphIdx.clamp(0, chapter.paragraphs.length - 1);
    final ctrl = _controllerForChapter(chapterIdx);
    if (!ctrl.hasClients) return;

    final keyCtx = _paragraphKeys[chapterIdx]?[clampedIdx]?.currentContext;
    if (keyCtx != null) {
      Scrollable.ensureVisible(keyCtx, alignment: 0.0, duration: Duration.zero);
      return;
    }

    final maxExtent = ctrl.position.maxScrollExtent;
    if (maxExtent <= 0) return;
    final estimated = (clampedIdx / chapter.paragraphs.length) * maxExtent;
    ctrl.jumpTo(estimated.clamp(0.0, maxExtent));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final retryCtx = _paragraphKeys[chapterIdx]?[clampedIdx]?.currentContext;
      if (retryCtx != null) {
        Scrollable.ensureVisible(retryCtx,
            alignment: 0.0, duration: Duration.zero);
      }
    });
  }

  Future<void> _saveSelectedQuote(
    String quoteText,
    int chapterIdx, {
    String highlightColor = EpubHighlightHelper.colorAmber,
  }) async {
    final clean = quoteText.trim();
    if (clean.isEmpty) return;
    final chapterNumber = chapterIdx + 1;
    final paragraphs =
        _epubBook != null && chapterIdx < _epubBook!.chapters.length
            ? _epubBook!.chapters[chapterIdx].paragraphs
            : const <String>[];
    final paragraphIdx = EpubHighlightHelper.resolveParagraphIndex(
      paragraphs: paragraphs,
      selectedText: clean,
      hintIndex: _currentParagraphIndex,
    );

    await _bookDao.insertBookNote(
      BookNotesCompanion.insert(
        id: _uuid.v4(),
        bookId: widget.book.id,
        noteType: 'quote',
        content: clean,
        pageNumber: drift.Value(chapterNumber),
        paragraphIndex: drift.Value(paragraphIdx),
        highlightColor: drift.Value(highlightColor),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _loadQuotes();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quote highlighted in Chapter $chapterNumber! ✨'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _showHighlightEditorSheet(BookNote note) async {
    final isDark = _themeMode == EpubThemeMode.night;
    final result = await showModalBottomSheet<_HighlightEditResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _themeMode.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => _EpubHighlightEditorSheet(
        note: note,
        textColor: _themeMode.textColor,
        isDark: isDark,
      ),
    );
    if (result == null) return;

    if (result.delete) {
      await _sessionDao.deleteNote(note.id);
      await _loadQuotes();
    } else {
      await _sessionDao.updateBookNoteHighlight(
        id: note.id,
        highlightColor: result.color,
        annotation: result.annotation.isEmpty ? null : result.annotation,
      );
      await _loadQuotes();
    }
  }

  Future<void> _recordReadingSession() async {
    final durationSeconds =
        ((DateTime.now().millisecondsSinceEpoch - _sessionStartTime) / 1000)
            .round();

    final startCh1 = _initialChapterIndex + 1;
    final endCh1 = _currentChapterIndex + 1;

    // Only record if reader was open for at least 5 seconds
    if (durationSeconds >= 5) {
      try {
        await _sessionDao.insertSession(
          ReadingSessionsCompanion.insert(
            id: _uuid.v4(),
            bookId: widget.book.id,
            startTime: _sessionStartTime,
            durationSeconds: durationSeconds,
            startPage: startCh1,
            endPage: endCh1 >= startCh1 ? endCh1 : startCh1,
          ),
        );

        final totalChapters = _epubBook?.chapters.length ?? 1;
        final isFinished = endCh1 >= totalChapters;
        final now = DateTime.now().millisecondsSinceEpoch;

        await _bookDao.updateBook(
          _currentBook.copyWith(
            lastReadPage: endCh1,
            lastReadParagraphIndex: drift.Value(_currentParagraphIndex),
            lastReadAt: drift.Value(now),
            status:
                isFinished ? ReadingStatus.finished.id : _currentBook.status,
            finishedAt: isFinished
                ? drift.Value(_currentBook.finishedAt ?? now)
                : drift.Value(_currentBook.finishedAt),
            updatedAt: now,
          ),
        );

        if (isFinished && _currentBook.status != ReadingStatus.finished.id) {
          final existingCycles =
              await _sessionDao.getReadCyclesForBook(_currentBook.id);
          if (existingCycles.isNotEmpty || _currentBook.finishedAt != null) {
            final nextCycle = existingCycles.isEmpty
                ? 2
                : existingCycles
                        .map((c) => c.cycleNumber)
                        .reduce((a, b) => a > b ? a : b) +
                    1;
            await _sessionDao.insertReadCycle(
              ReadCyclesCompanion.insert(
                id: _uuid.v4(),
                bookId: _currentBook.id,
                cycleNumber: drift.Value(nextCycle),
                startedAt: drift.Value(_sessionStartTime),
                finishedAt: drift.Value(now),
                createdAt: now,
              ),
            );
          }
        }
      } catch (_) {}
    } else {
      await _persistCurrentPosition();
    }
  }

  TextStyle _getTextStyle() {
    String? family;
    List<String>? fallback;
    final useAndroidFonts = defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.linux;
    switch (_fontFamily) {
      case 'Accessible':
        family = 'AtkinsonHyperlegible';
        fallback = const ['Roboto'];
        break;
      case 'Monospace':
        family = useAndroidFonts ? 'monospace' : 'Courier';
        fallback = const ['monospace', 'Roboto'];
        break;
      case 'Sans':
        family = null; // System sans-serif default
        fallback = const ['Roboto'];
        break;
      case 'Serif':
      default:
        family = 'Literata';
        fallback = const ['serif', 'Roboto'];
        break;
    }

    return TextStyle(
      fontSize: _fontSize,
      fontFamily: family,
      fontFamilyFallback: fallback,
      height: 1.65,
      color: _themeMode.textColor,
      letterSpacing: 0.2,
    );
  }

  void _showTableOfContents() {
    if (_epubBook == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: _themeMode.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Table of Contents',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _themeMode.textColor,
                      ),
                    ),
                    Text(
                      '${_epubBook!.chapters.length} Chapters',
                      style: TextStyle(
                        fontSize: 13,
                        color: _themeMode.textColor.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: _epubBook!.chapters.length,
                  separatorBuilder: (_, __) => Divider(
                      height: 1, color: _themeMode.textColor.withOpacity(0.1)),
                  itemBuilder: (ctx, index) {
                    final chapter = _epubBook!.chapters[index];
                    final isCurrent = index == _currentChapterIndex;

                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 12,
                        backgroundColor: isCurrent
                            ? Theme.of(context).primaryColor
                            : _themeMode.textColor.withOpacity(0.1),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 10,
                            color:
                                isCurrent ? Colors.white : _themeMode.textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        chapter.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isCurrent ? FontWeight.bold : FontWeight.normal,
                          color: isCurrent
                              ? Theme.of(context).primaryColor
                              : _themeMode.textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${chapter.wordCount} words',
                        style: TextStyle(
                          fontSize: 11,
                          color: _themeMode.textColor.withOpacity(0.6),
                        ),
                      ),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _pageController.jumpToPage(index);
                        setState(() => _currentChapterIndex = index);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool get _isCurrentChapterBookmarked =>
      _bookmarks.any((b) => b.pageNumber == (_currentChapterIndex + 1));

  Future<void> _toggleBookmark() async {
    final humanChapter = _currentChapterIndex + 1;
    final sessionDao = ref.read(sessionDaoProvider);
    final messenger = ScaffoldMessenger.of(context);
    final chapterTitle =
        (_epubBook != null && _currentChapterIndex < _epubBook!.chapters.length)
            ? _epubBook!.chapters[_currentChapterIndex].title
            : 'Chapter $humanChapter';

    if (_isCurrentChapterBookmarked) {
      await sessionDao.deleteBookmarkForPage(widget.book.id, humanChapter);
      await _loadBookmarks();
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Bookmark removed from Chapter $humanChapter'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      final title = await TextPromptDialog.show(
        context,
        title: 'Bookmark Chapter $humanChapter 🔖',
        initialValue: chapterTitle,
        labelText: 'Bookmark Label (optional)',
        hintText: 'e.g. Chapter title or thought...',
        confirmLabel: 'Save Bookmark',
      );

      if (title != null && mounted) {
        final label = title.isNotEmpty ? title : chapterTitle;
        await sessionDao.insertNote(
          BookNotesCompanion.insert(
            id: _uuid.v4(),
            bookId: widget.book.id,
            noteType: 'bookmark',
            content: label,
            pageNumber: drift.Value(humanChapter),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
        await _loadBookmarks();
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text('Chapter $humanChapter bookmarked! 🔖'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  void _showBookmarksSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _themeMode.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.bookmarks, color: Colors.amber),
                          const SizedBox(width: 8),
                          Text(
                            'Bookmarks (${_bookmarks.length})',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _themeMode.textColor,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: _themeMode.textColor),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (_bookmarks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(Icons.bookmark_border,
                            size: 48,
                            color: _themeMode.textColor.withOpacity(0.4)),
                        const SizedBox(height: 12),
                        Text(
                          'No bookmarks yet.',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _themeMode.textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap the bookmark icon in the top bar to bookmark this chapter.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: _themeMode.textColor.withOpacity(0.6)),
                        ),
                      ],
                    ),
                  )
                else
                  Expanded(
                    child: ListView.separated(
                      itemCount: _bookmarks.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: _themeMode.textColor.withOpacity(0.1),
                      ),
                      itemBuilder: (ctx, i) {
                        final bm = _bookmarks[i];
                        final chNum = bm.pageNumber ?? 1;
                        final isCurrent = chNum == (_currentChapterIndex + 1);

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isCurrent
                                ? Colors.amber.shade700
                                : Colors.amber.shade100,
                            foregroundColor: isCurrent
                                ? Colors.white
                                : Colors.amber.shade900,
                            child: Text(
                              '$chNum',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          title: Text(
                            bm.content.isNotEmpty
                                ? bm.content
                                : 'Chapter $chNum',
                            style: TextStyle(
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isCurrent
                                  ? Theme.of(context).primaryColor
                                  : _themeMode.textColor,
                            ),
                          ),
                          subtitle: Text(
                            'Chapter $chNum',
                            style: TextStyle(
                                color: _themeMode.textColor.withOpacity(0.6)),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent),
                                tooltip: 'Delete bookmark',
                                onPressed: () async {
                                  final sessionDao =
                                      ref.read(sessionDaoProvider);
                                  await sessionDao.deleteNote(bm.id);
                                  await _loadBookmarks();
                                  setSheetState(() {});
                                },
                              ),
                              Icon(Icons.chevron_right,
                                  color: _themeMode.textColor.withOpacity(0.4)),
                            ],
                          ),
                          onTap: () {
                            Navigator.of(ctx).pop();
                            final targetIndex = chNum - 1;
                            _pageController.jumpToPage(targetIndex);
                            setState(() => _currentChapterIndex = targetIndex);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showTypographySettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _themeMode.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reading Preferences',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _themeMode.textColor,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Font Size Slider
                    Row(
                      children: [
                        Text('A',
                            style: TextStyle(
                                fontSize: 13, color: _themeMode.textColor)),
                        Expanded(
                          child: Slider(
                            value: _fontSize,
                            min: 13.0,
                            max: 26.0,
                            divisions: 13,
                            label: '${_fontSize.toInt()} pt',
                            onChanged: (val) {
                              setSheetState(() => _fontSize = val);
                              setState(() => _fontSize = val);
                              _savePreferences();
                            },
                          ),
                        ),
                        Text('A',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _themeMode.textColor)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Font Family Toggle (including bundled OFL Literata & Atkinson Hyperlegible)
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: ['Serif', 'Accessible', 'Sans', 'Monospace']
                          .map((font) {
                        final isSelected = _fontFamily == font;
                        return ChoiceChip(
                          label: Text(font),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setSheetState(() => _fontFamily = font);
                              setState(() => _fontFamily = font);
                              _savePreferences();
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Theme Mode Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: EpubThemeMode.values.map((mode) {
                        final isSelected = _themeMode == mode;
                        return GestureDetector(
                          onTap: () {
                            setSheetState(() => _themeMode = mode);
                            setState(() => _themeMode = mode);
                            _savePreferences();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: mode.backgroundColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey.shade400,
                                width: isSelected ? 2.5 : 1.0,
                              ),
                            ),
                            child: Text(
                              mode.label,
                              style: TextStyle(
                                color: mode.textColor,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.book.title)),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Unpacking and loading EPUB eBook...'),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null ||
        _epubBook == null ||
        _epubBook!.chapters.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.book.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.menu_book, size: 56, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  _errorMessage ?? 'No readable chapters found in EPUB.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _loadEpub();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final totalChapters = _epubBook!.chapters.length;
    final currentChapter = _epubBook!.chapters[_currentChapterIndex];
    final progressPercent = totalChapters > 0
        ? ((_currentChapterIndex + 1) / totalChapters * 100).toInt()
        : 0;

    return Scaffold(
      backgroundColor: _themeMode.backgroundColor,
      appBar: AppBar(
        backgroundColor: _themeMode.appBarColor,
        foregroundColor: _themeMode.textColor,
        elevation: 0.5,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.book.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              currentChapter.title,
              style: TextStyle(
                fontSize: 11,
                color: _themeMode.textColor.withOpacity(0.7),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isCurrentChapterBookmarked
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: _isCurrentChapterBookmarked ? Colors.amber : null,
            ),
            tooltip: _isCurrentChapterBookmarked
                ? 'Remove Bookmark (Chapter ${_currentChapterIndex + 1})'
                : 'Bookmark Chapter ${_currentChapterIndex + 1}',
            onPressed: _toggleBookmark,
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: _bookmarks.isNotEmpty,
              label: Text('${_bookmarks.length}'),
              child: const Icon(Icons.bookmarks_outlined),
            ),
            tooltip: 'View Bookmarks (${_bookmarks.length})',
            onPressed: _showBookmarksSheet,
          ),
          IconButton(
            icon: const Icon(Icons.format_size),
            tooltip: 'Typography & Theme',
            onPressed: _showTypographySettings,
          ),
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: 'Table of Contents',
            onPressed: _showTableOfContents,
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: totalChapters,
        onPageChanged: (index) async {
          setState(() {
            _currentChapterIndex = index;
            _currentParagraphIndex = 0;
          });
          await _bookDao.updateBookEpubProgress(
            widget.book.id,
            chapterNumber: index + 1,
            paragraphIndex: 0,
          );
        },
        itemBuilder: (context, chapterIdx) {
          final chapter = _epubBook!.chapters[chapterIdx];
          final paragraphs = chapter.paragraphs;
          final scrollController = _controllerForChapter(chapterIdx);
          final viewportKey = _viewportKeyForChapter(chapterIdx);

          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis == Axis.vertical) {
                _updateTopVisibleParagraph(chapterIdx);
              }
              return false;
            },
            child: SelectionArea(
              onSelectionChanged: (content) {
                _selectedText = content?.plainText;
              },
              contextMenuBuilder: (context, selectableRegionState) {
                final items = List<ContextMenuButtonItem>.from(
                  selectableRegionState.contextMenuButtonItems,
                );
                items.insert(
                  0,
                  ContextMenuButtonItem(
                    label: 'Save Quote',
                    onPressed: () {
                      final quote = _selectedText?.trim() ?? '';
                      selectableRegionState.hideToolbar();
                      if (quote.isNotEmpty) {
                        unawaited(_saveSelectedQuote(
                          quote,
                          chapterIdx,
                          highlightColor: EpubHighlightHelper.colorAmber,
                        ));
                      }
                    },
                  ),
                );
                items.insert(
                  1,
                  ContextMenuButtonItem(
                    label: 'Highlight Mint',
                    onPressed: () {
                      final quote = _selectedText?.trim() ?? '';
                      selectableRegionState.hideToolbar();
                      if (quote.isNotEmpty) {
                        unawaited(_saveSelectedQuote(
                          quote,
                          chapterIdx,
                          highlightColor: EpubHighlightHelper.colorMint,
                        ));
                      }
                    },
                  ),
                );
                return AdaptiveTextSelectionToolbar.buttonItems(
                  anchors: selectableRegionState.contextMenuAnchors,
                  buttonItems: items,
                );
              },
              child: ListView.builder(
                key: viewportKey,
                controller: scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
                itemCount: paragraphs.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    // Chapter Heading
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Text(
                          chapter.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: _fontSize + 5,
                            fontWeight: FontWeight.bold,
                            fontFamily: _getTextStyle().fontFamily,
                            fontFamilyFallback:
                                _getTextStyle().fontFamilyFallback,
                            color: _themeMode.textColor,
                          ),
                        ),
                      ),
                    );
                  }
                  if (index == paragraphs.length + 1) {
                    // Chapter Footer
                    return Column(
                      children: [
                        const SizedBox(height: 36),
                        Center(
                          child: Text(
                            '— End of Chapter ${chapterIdx + 1} —',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: _themeMode.textColor.withOpacity(0.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                      ],
                    );
                  }

                  // Individual Paragraph with optional persistent visual highlights
                  final paragraphIdx = index - 1;
                  final p = paragraphs[paragraphIdx];
                  final chapterQuotes = _quotes
                      .where((q) => q.pageNumber == chapterIdx + 1)
                      .toList();
                  final segments = EpubHighlightHelper.findSegments(
                    paragraphText: p,
                    chapterQuotes: chapterQuotes,
                    paragraphIndex: paragraphIdx,
                  );

                  final recKey = '${chapterIdx}_$paragraphIdx';
                  final priorRecognizers =
                      _paragraphHighlightRecognizers.remove(recKey);
                  if (priorRecognizers != null) {
                    for (final rec in priorRecognizers) {
                      rec.dispose();
                    }
                  }
                  final paragraphRecognizers = <TapGestureRecognizer>[];
                  if (segments.isNotEmpty) {
                    _paragraphHighlightRecognizers[recKey] =
                        paragraphRecognizers;
                  }

                  return Padding(
                    key: _paragraphKey(chapterIdx, paragraphIdx),
                    padding: EdgeInsets.only(bottom: _fontSize * 0.75),
                    child: segments.isEmpty
                        ? Text(
                            p,
                            textAlign: TextAlign.justify,
                            style: _getTextStyle(),
                          )
                        : Text.rich(
                            EpubHighlightHelper.buildParagraphSpan(
                              paragraphText: p,
                              baseStyle: _getTextStyle(),
                              segments: segments,
                              isDark: _themeMode == EpubThemeMode.night,
                              onTapHighlight: _showHighlightEditorSheet,
                              createdRecognizers: paragraphRecognizers,
                            ),
                            textAlign: TextAlign.justify,
                          ),
                  );
                },
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        color: _themeMode.appBarColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 16),
                tooltip: 'Previous Chapter',
                color: _themeMode.textColor,
                onPressed: _currentChapterIndex > 0
                    ? () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                        );
                      }
                    : null,
              ),
              Expanded(
                child: Text(
                  'Chapter ${_currentChapterIndex + 1} of $totalChapters ($progressPercent%)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _themeMode.textColor.withOpacity(0.85),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 16),
                tooltip: 'Next Chapter',
                color: _themeMode.textColor,
                onPressed: _currentChapterIndex < totalChapters - 1
                    ? () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                        );
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightEditResult {
  final bool delete;
  final String color;
  final String annotation;

  const _HighlightEditResult({
    this.delete = false,
    this.color = EpubHighlightHelper.colorAmber,
    this.annotation = '',
  });
}

class _EpubHighlightEditorSheet extends StatefulWidget {
  final BookNote note;
  final Color textColor;
  final bool isDark;

  const _EpubHighlightEditorSheet({
    required this.note,
    required this.textColor,
    required this.isDark,
  });

  @override
  State<_EpubHighlightEditorSheet> createState() =>
      _EpubHighlightEditorSheetState();
}

class _EpubHighlightEditorSheetState extends State<_EpubHighlightEditorSheet> {
  late final TextEditingController _annotationCtrl;
  late String _selectedColor;

  @override
  void initState() {
    super.initState();
    _annotationCtrl = TextEditingController(text: widget.note.annotation ?? '');
    _selectedColor =
        widget.note.highlightColor ?? EpubHighlightHelper.colorAmber;
  }

  @override
  void dispose() {
    _annotationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Highlight & Note (Ch ${widget.note.pageNumber ?? 1})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: widget.textColor,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: widget.textColor),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: EpubHighlightHelper.backgroundColorFor(
                    _selectedColor,
                    isDark: widget.isDark,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '"${widget.note.content}"',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    fontSize: 14,
                    color: widget.textColor,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Amber'),
                    selected: _selectedColor == EpubHighlightHelper.colorAmber,
                    onSelected: (_) => setState(
                      () => _selectedColor = EpubHighlightHelper.colorAmber,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Mint'),
                    selected: _selectedColor == EpubHighlightHelper.colorMint,
                    onSelected: (_) => setState(
                      () => _selectedColor = EpubHighlightHelper.colorMint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _annotationCtrl,
                maxLines: 3,
                style: TextStyle(color: widget.textColor),
                decoration: InputDecoration(
                  labelText: 'Personal Note (optional)',
                  labelStyle: TextStyle(
                    color: widget.textColor.withOpacity(0.7),
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    label: const Text(
                      'Remove',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    onPressed: () => Navigator.of(context).pop(
                      const _HighlightEditResult(delete: true),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(
                      _HighlightEditResult(
                        color: _selectedColor,
                        annotation: _annotationCtrl.text.trim(),
                      ),
                    ),
                    child: const Text('Save Note'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
