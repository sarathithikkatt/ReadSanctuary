import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';

import '../../../../core/constants/book_formats.dart';
import '../../../../core/constants/reading_statuses.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/image_storage_helper.dart';
import '../../../../data/local/database.dart';
import '../../../../data/services/lending_reminder_service.dart';

/// Modal dialog for editing book metadata: title, subtitle/borrower, page count or audiobook duration, format, status, lending reminder, series, rating.
class EditBookDialog extends StatefulWidget {
  final Book book;
  final BookDao bookDao;
  final LendingReminderService? reminderService;

  const EditBookDialog({
    super.key,
    required this.book,
    required this.bookDao,
    this.reminderService,
  });

  static Future<void> show(
    BuildContext context,
    Book book,
    BookDao bookDao, {
    LendingReminderService? reminderService,
  }) {
    return showDialog(
      context: context,
      builder: (context) => EditBookDialog(
        book: book,
        bookDao: bookDao,
        reminderService: reminderService,
      ),
    );
  }

  @override
  State<EditBookDialog> createState() => _EditBookDialogState();
}

class _EditBookDialogState extends State<EditBookDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _pageCtrl;
  late final TextEditingController _totalDurationCtrl;
  late final TextEditingController _listenedDurationCtrl;
  late final TextEditingController _remindDaysCtrl;
  late final TextEditingController _seriesNameCtrl;
  late final TextEditingController _seriesIdxCtrl;

  late double _rating;
  late double _ratingPlot;
  late double _ratingCharacters;
  late double _ratingWriting;
  late double _ratingPacing;
  bool _showSubRatings = false;

  late String _status;
  late String _format;
  int? _lentAt;
  String? _pdfPath;
  String? _audioPath;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.book.title);
    _subtitleCtrl = TextEditingController(text: widget.book.subtitle ?? '');
    _pageCtrl = TextEditingController(text: '${widget.book.pageCount}');
    _totalDurationCtrl = TextEditingController(
      text: widget.book.totalDurationMinutes != null
          ? Formatters.formatHhMm(widget.book.totalDurationMinutes)
          : '',
    );
    _listenedDurationCtrl = TextEditingController(
      text: widget.book.listenedDurationMinutes != null
          ? Formatters.formatHhMm(widget.book.listenedDurationMinutes)
          : '',
    );
    _remindDaysCtrl = TextEditingController(
      text: widget.book.remindAfterDays?.toString() ?? '',
    );
    _seriesNameCtrl = TextEditingController(text: widget.book.seriesName ?? '');
    _seriesIdxCtrl = TextEditingController(
      text: widget.book.seriesIndex != null ? '${widget.book.seriesIndex}' : '',
    );
    _rating = widget.book.rating ?? 0.0;
    _ratingPlot = widget.book.ratingPlot ?? 0.0;
    _ratingCharacters = widget.book.ratingCharacters ?? 0.0;
    _ratingWriting = widget.book.ratingWriting ?? 0.0;
    _ratingPacing = widget.book.ratingPacing ?? 0.0;
    _showSubRatings = (_ratingPlot > 0 ||
        _ratingCharacters > 0 ||
        _ratingWriting > 0 ||
        _ratingPacing > 0);
    _status = widget.book.status;
    _format = widget.book.format;
    _lentAt = widget.book.lentAt;
    _pdfPath = widget.book.pdfPath;
    _audioPath = widget.book.audioPath;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _pageCtrl.dispose();
    _totalDurationCtrl.dispose();
    _listenedDurationCtrl.dispose();
    _remindDaysCtrl.dispose();
    _seriesNameCtrl.dispose();
    _seriesIdxCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final isAudiobook = _format == BookFormat.audiobook.id;
    final pages = isAudiobook
        ? widget.book.pageCount
        : (int.tryParse(_pageCtrl.text.trim()) ?? widget.book.pageCount);
    final totalMinutes = isAudiobook
        ? (Formatters.parseHhMm(_totalDurationCtrl.text) ??
            widget.book.totalDurationMinutes)
        : widget.book.totalDurationMinutes;
    final listenedMinutes = isAudiobook
        ? (Formatters.parseHhMm(_listenedDurationCtrl.text) ??
            widget.book.listenedDurationMinutes)
        : widget.book.listenedDurationMinutes;
    final isLent = _status == ReadingStatus.lent.id;
    final effectiveLentAt =
        isLent ? (_lentAt ?? widget.book.lentAt ?? now) : null;
    final effectiveRemindDays =
        isLent ? int.tryParse(_remindDaysCtrl.text.trim()) : null;
    final seriesIdx = double.tryParse(_seriesIdxCtrl.text.trim());

    final updatedBook = widget.book.copyWith(
      title: _titleCtrl.text.trim().isNotEmpty
          ? _titleCtrl.text.trim()
          : widget.book.title,
      subtitle: drift.Value(
        _subtitleCtrl.text.trim().isNotEmpty ? _subtitleCtrl.text.trim() : null,
      ),
      pageCount: pages,
      format: _format,
      status: _status,
      finishedAt: _status == 'finished'
          ? drift.Value(widget.book.finishedAt ?? now)
          : const drift.Value(null),
      totalDurationMinutes: drift.Value(totalMinutes),
      listenedDurationMinutes: drift.Value(listenedMinutes),
      lentAt: drift.Value(effectiveLentAt),
      remindAfterDays: drift.Value(effectiveRemindDays),
      rating: drift.Value(_rating > 0 ? _rating : null),
      ratingPlot: drift.Value(_ratingPlot > 0 ? _ratingPlot : null),
      ratingCharacters:
          drift.Value(_ratingCharacters > 0 ? _ratingCharacters : null),
      ratingWriting: drift.Value(_ratingWriting > 0 ? _ratingWriting : null),
      ratingPacing: drift.Value(_ratingPacing > 0 ? _ratingPacing : null),
      seriesName: drift.Value(
        _seriesNameCtrl.text.trim().isNotEmpty
            ? _seriesNameCtrl.text.trim()
            : null,
      ),
      seriesIndex: drift.Value(seriesIdx),
      pdfPath: drift.Value(_pdfPath),
      audioPath: drift.Value(_audioPath),
      updatedAt: now,
    );

    await widget.bookDao.updateBook(updatedBook);

    try {
      final reminder = widget.reminderService ?? LendingReminderService();
      await reminder.syncForBook(updatedBook);
    } catch (_) {}

    if (mounted) Navigator.of(context).pop();
  }

  void _calculateAverageRating() {
    final values = [
      _ratingPlot,
      _ratingCharacters,
      _ratingWriting,
      _ratingPacing,
    ].where((v) => v > 0).toList();

    if (values.isNotEmpty) {
      final avg = values.reduce((a, b) => a + b) / values.length;
      // Round to nearest 0.25 increment
      final rounded = (avg * 4).round() / 4.0;
      setState(() {
        _rating = rounded.clamp(0.0, 5.0);
      });
    }
  }

  Widget _buildSubRatingSlider(IconData icon, String label, double value,
      ValueChanged<double> onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: Colors.grey.shade700),
                const SizedBox(width: 6),
                Text(label,
                    style: const TextStyle(fontSize: 13, fontFamily: 'Roboto')),
              ],
            ),
            Row(
              children: [
                Text(
                  value > 0 ? value.toStringAsFixed(2) : '—',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: value > 0 ? Colors.amber.shade800 : Colors.grey,
                    fontFamily: 'Roboto',
                  ),
                ),
                if (value > 0) ...[
                  const SizedBox(width: 3),
                  const Icon(Icons.star, size: 13, color: Colors.amber),
                ],
              ],
            ),
          ],
        ),
        Slider(
          value: value,
          min: 0.0,
          max: 5.0,
          divisions: 20, // 0.25 steps
          label: value > 0 ? value.toStringAsFixed(2) : 'None',
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Book Details'),
      content: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            if (_format == BookFormat.audiobook.id)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('audiobook_total_duration_field'),
                      controller: _totalDurationCtrl,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: 'Total Duration (hh:mm)',
                        hintText: 'e.g. 08:30',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const Key('audiobook_listened_duration_field'),
                      controller: _listenedDurationCtrl,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: 'Listened (hh:mm)',
                        hintText: 'e.g. 02:15',
                      ),
                    ),
                  ),
                ],
              )
            else
              TextField(
                key: const Key('book_page_count_field'),
                controller: _pageCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Page Count'),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _seriesNameCtrl,
                    decoration: const InputDecoration(labelText: 'Series Name'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: _seriesIdxCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Vol #',
                      hintText: '1.5',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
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
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Reading Status'),
              items: ReadingStatus.values
                  .map((s) =>
                      DropdownMenuItem(value: s.id, child: Text(s.label)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _status = val;
                    if (val == ReadingStatus.lent.id && _lentAt == null) {
                      _lentAt = DateTime.now().millisecondsSinceEpoch;
                      if (_remindDaysCtrl.text.trim().isEmpty) {
                        _remindDaysCtrl.text = '14';
                      }
                    }
                  });
                }
              },
            ),
            if (_status == ReadingStatus.lent.id) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _subtitleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Lent to (Borrower Name / Date)',
                  hintText: 'e.g. Alex (Oct 15)',
                  prefixIcon: Icon(Icons.handshake_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('lending_remind_days_field'),
                controller: _remindDaysCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Remind After (Days)',
                  hintText: 'e.g. 14',
                  prefixIcon: Icon(Icons.notifications_active_outlined),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (_format == BookFormat.audiobook.id)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: Icon(
                    _audioPath != null
                        ? Icons.audiotrack
                        : Icons.library_music_outlined,
                  ),
                  label: Text(
                    _audioPath != null
                        ? 'Audio: ${_audioPath!.split('/').last}'
                        : 'Attach Audiobook File (MP3 / M4B)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () async {
                    final storage = ImageStorageHelper();
                    final path = await storage.pickAndSaveAudiobook(
                        bookId: widget.book.id);
                    if (path != null && mounted) {
                      setState(() {
                        _audioPath = path;
                        _format = BookFormat.audiobook.id;
                      });
                    }
                  },
                ),
              )
            else
              Builder(
                builder: (context) {
                  final isEpub = _pdfPath != null &&
                      (_pdfPath!.toLowerCase().endsWith('.epub') ||
                          _pdfPath!.toLowerCase().endsWith('.epub3'));
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: Icon(_pdfPath != null
                          ? (isEpub ? Icons.auto_stories : Icons.picture_as_pdf)
                          : Icons.upload_file),
                      label: Text(
                        _pdfPath != null
                            ? '${isEpub ? "eBook" : "PDF"}: ${_pdfPath!.split('/').last}'
                            : 'Attach / Upload Book (PDF / EPUB)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPressed: () async {
                        final storage = ImageStorageHelper();
                        final path = await storage.pickAndSavePdf(
                            bookId: widget.book.id);
                        if (path != null && mounted) {
                          setState(() {
                            _pdfPath = path;
                            _format = BookFormat.ebook.id;
                          });
                        }
                      },
                    ),
                  );
                },
              ),
            const SizedBox(height: 16),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Overall Rating:',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontFamily: 'Roboto')),
                Row(
                  children: [
                    Text(
                      _rating > 0 ? _rating.toStringAsFixed(2) : 'No rating',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            _rating > 0 ? Colors.amber.shade800 : Colors.grey,
                        fontFamily: 'Roboto',
                      ),
                    ),
                    if (_rating > 0) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                    ],
                  ],
                ),
              ],
            ),
            Slider(
              value: _rating,
              min: 0.0,
              max: 5.0,
              divisions: 20, // 0.25 steps
              label: _rating > 0 ? _rating.toStringAsFixed(2) : '0.0',
              onChanged: (val) => setState(() => _rating = val),
            ),
            const SizedBox(height: 4),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _showSubRatings = !_showSubRatings),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.tune, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Sub-Ratings Breakdown',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      _showSubRatings
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            if (_showSubRatings) ...[
              const SizedBox(height: 8),
              _buildSubRatingSlider(Icons.menu_book_outlined, 'Plot',
                  _ratingPlot, (val) => setState(() => _ratingPlot = val)),
              _buildSubRatingSlider(
                  Icons.people_outline,
                  'Characters',
                  _ratingCharacters,
                  (val) => setState(() => _ratingCharacters = val)),
              _buildSubRatingSlider(Icons.edit_note, 'Writing', _ratingWriting,
                  (val) => setState(() => _ratingWriting = val)),
              _buildSubRatingSlider(Icons.speed, 'Pacing', _ratingPacing,
                  (val) => setState(() => _ratingPacing = val)),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact),
                  icon: const Icon(Icons.auto_awesome, size: 15),
                  label: const Text('Auto-Average to Overall',
                      style: TextStyle(fontSize: 12)),
                  onPressed: _calculateAverageRating,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
