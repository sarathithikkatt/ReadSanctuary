// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isbn13Meta = const VerificationMeta('isbn13');
  @override
  late final GeneratedColumn<String> isbn13 = GeneratedColumn<String>(
      'isbn13', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subtitleMeta =
      const VerificationMeta('subtitle');
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
      'subtitle', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _publisherMeta =
      const VerificationMeta('publisher');
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
      'publisher', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _publishYearMeta =
      const VerificationMeta('publishYear');
  @override
  late final GeneratedColumn<String> publishYear = GeneratedColumn<String>(
      'publish_year', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _authorsMeta =
      const VerificationMeta('authors');
  @override
  late final GeneratedColumn<String> authors = GeneratedColumn<String>(
      'authors', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pageCountMeta =
      const VerificationMeta('pageCount');
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
      'page_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(250));
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
      'format', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('paperback'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _finishedAtMeta =
      const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<int> finishedAt = GeneratedColumn<int>(
      'finished_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _seriesNameMeta =
      const VerificationMeta('seriesName');
  @override
  late final GeneratedColumn<String> seriesName = GeneratedColumn<String>(
      'series_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _seriesIndexMeta =
      const VerificationMeta('seriesIndex');
  @override
  late final GeneratedColumn<double> seriesIndex = GeneratedColumn<double>(
      'series_index', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _coverPathMeta =
      const VerificationMeta('coverPath');
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
      'cover_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backCoverPathMeta =
      const VerificationMeta('backCoverPath');
  @override
  late final GeneratedColumn<String> backCoverPath = GeneratedColumn<String>(
      'back_cover_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customSpinePathMeta =
      const VerificationMeta('customSpinePath');
  @override
  late final GeneratedColumn<String> customSpinePath = GeneratedColumn<String>(
      'custom_spine_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _pdfPathMeta =
      const VerificationMeta('pdfPath');
  @override
  late final GeneratedColumn<String> pdfPath = GeneratedColumn<String>(
      'pdf_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _audioPathMeta =
      const VerificationMeta('audioPath');
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
      'audio_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastReadPageMeta =
      const VerificationMeta('lastReadPage');
  @override
  late final GeneratedColumn<int> lastReadPage = GeneratedColumn<int>(
      'last_read_page', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _lastReadParagraphIndexMeta =
      const VerificationMeta('lastReadParagraphIndex');
  @override
  late final GeneratedColumn<int> lastReadParagraphIndex = GeneratedColumn<int>(
      'last_read_paragraph_index', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _totalDurationMinutesMeta =
      const VerificationMeta('totalDurationMinutes');
  @override
  late final GeneratedColumn<int> totalDurationMinutes = GeneratedColumn<int>(
      'total_duration_minutes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _listenedDurationMinutesMeta =
      const VerificationMeta('listenedDurationMinutes');
  @override
  late final GeneratedColumn<int> listenedDurationMinutes =
      GeneratedColumn<int>('listened_duration_minutes', aliasedName, true,
          type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lentAtMeta = const VerificationMeta('lentAt');
  @override
  late final GeneratedColumn<int> lentAt = GeneratedColumn<int>(
      'lent_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _remindAfterDaysMeta =
      const VerificationMeta('remindAfterDays');
  @override
  late final GeneratedColumn<int> remindAfterDays = GeneratedColumn<int>(
      'remind_after_days', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _spineColorHexMeta =
      const VerificationMeta('spineColorHex');
  @override
  late final GeneratedColumn<int> spineColorHex = GeneratedColumn<int>(
      'spine_color_hex', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _spineTextHexMeta =
      const VerificationMeta('spineTextHex');
  @override
  late final GeneratedColumn<int> spineTextHex = GeneratedColumn<int>(
      'spine_text_hex', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
      'rating', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _ratingPlotMeta =
      const VerificationMeta('ratingPlot');
  @override
  late final GeneratedColumn<double> ratingPlot = GeneratedColumn<double>(
      'rating_plot', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _ratingCharactersMeta =
      const VerificationMeta('ratingCharacters');
  @override
  late final GeneratedColumn<double> ratingCharacters = GeneratedColumn<double>(
      'rating_characters', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _ratingWritingMeta =
      const VerificationMeta('ratingWriting');
  @override
  late final GeneratedColumn<double> ratingWriting = GeneratedColumn<double>(
      'rating_writing', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _ratingPacingMeta =
      const VerificationMeta('ratingPacing');
  @override
  late final GeneratedColumn<double> ratingPacing = GeneratedColumn<double>(
      'rating_pacing', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lastReadAtMeta =
      const VerificationMeta('lastReadAt');
  @override
  late final GeneratedColumn<int> lastReadAt = GeneratedColumn<int>(
      'last_read_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        isbn13,
        title,
        subtitle,
        description,
        publisher,
        publishYear,
        authors,
        pageCount,
        format,
        status,
        finishedAt,
        seriesName,
        seriesIndex,
        coverPath,
        backCoverPath,
        customSpinePath,
        pdfPath,
        audioPath,
        lastReadPage,
        lastReadParagraphIndex,
        totalDurationMinutes,
        listenedDurationMinutes,
        lentAt,
        remindAfterDays,
        spineColorHex,
        spineTextHex,
        rating,
        ratingPlot,
        ratingCharacters,
        ratingWriting,
        ratingPacing,
        lastReadAt,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(Insertable<Book> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('isbn13')) {
      context.handle(_isbn13Meta,
          isbn13.isAcceptableOrUnknown(data['isbn13']!, _isbn13Meta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(_subtitleMeta,
          subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('publisher')) {
      context.handle(_publisherMeta,
          publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta));
    }
    if (data.containsKey('publish_year')) {
      context.handle(
          _publishYearMeta,
          publishYear.isAcceptableOrUnknown(
              data['publish_year']!, _publishYearMeta));
    }
    if (data.containsKey('authors')) {
      context.handle(_authorsMeta,
          authors.isAcceptableOrUnknown(data['authors']!, _authorsMeta));
    } else if (isInserting) {
      context.missing(_authorsMeta);
    }
    if (data.containsKey('page_count')) {
      context.handle(_pageCountMeta,
          pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta));
    }
    if (data.containsKey('format')) {
      context.handle(_formatMeta,
          format.isAcceptableOrUnknown(data['format']!, _formatMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
          _finishedAtMeta,
          finishedAt.isAcceptableOrUnknown(
              data['finished_at']!, _finishedAtMeta));
    }
    if (data.containsKey('series_name')) {
      context.handle(
          _seriesNameMeta,
          seriesName.isAcceptableOrUnknown(
              data['series_name']!, _seriesNameMeta));
    }
    if (data.containsKey('series_index')) {
      context.handle(
          _seriesIndexMeta,
          seriesIndex.isAcceptableOrUnknown(
              data['series_index']!, _seriesIndexMeta));
    }
    if (data.containsKey('cover_path')) {
      context.handle(_coverPathMeta,
          coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta));
    }
    if (data.containsKey('back_cover_path')) {
      context.handle(
          _backCoverPathMeta,
          backCoverPath.isAcceptableOrUnknown(
              data['back_cover_path']!, _backCoverPathMeta));
    }
    if (data.containsKey('custom_spine_path')) {
      context.handle(
          _customSpinePathMeta,
          customSpinePath.isAcceptableOrUnknown(
              data['custom_spine_path']!, _customSpinePathMeta));
    }
    if (data.containsKey('pdf_path')) {
      context.handle(_pdfPathMeta,
          pdfPath.isAcceptableOrUnknown(data['pdf_path']!, _pdfPathMeta));
    }
    if (data.containsKey('audio_path')) {
      context.handle(_audioPathMeta,
          audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta));
    }
    if (data.containsKey('last_read_page')) {
      context.handle(
          _lastReadPageMeta,
          lastReadPage.isAcceptableOrUnknown(
              data['last_read_page']!, _lastReadPageMeta));
    }
    if (data.containsKey('last_read_paragraph_index')) {
      context.handle(
          _lastReadParagraphIndexMeta,
          lastReadParagraphIndex.isAcceptableOrUnknown(
              data['last_read_paragraph_index']!, _lastReadParagraphIndexMeta));
    }
    if (data.containsKey('total_duration_minutes')) {
      context.handle(
          _totalDurationMinutesMeta,
          totalDurationMinutes.isAcceptableOrUnknown(
              data['total_duration_minutes']!, _totalDurationMinutesMeta));
    }
    if (data.containsKey('listened_duration_minutes')) {
      context.handle(
          _listenedDurationMinutesMeta,
          listenedDurationMinutes.isAcceptableOrUnknown(
              data['listened_duration_minutes']!,
              _listenedDurationMinutesMeta));
    }
    if (data.containsKey('lent_at')) {
      context.handle(_lentAtMeta,
          lentAt.isAcceptableOrUnknown(data['lent_at']!, _lentAtMeta));
    }
    if (data.containsKey('remind_after_days')) {
      context.handle(
          _remindAfterDaysMeta,
          remindAfterDays.isAcceptableOrUnknown(
              data['remind_after_days']!, _remindAfterDaysMeta));
    }
    if (data.containsKey('spine_color_hex')) {
      context.handle(
          _spineColorHexMeta,
          spineColorHex.isAcceptableOrUnknown(
              data['spine_color_hex']!, _spineColorHexMeta));
    } else if (isInserting) {
      context.missing(_spineColorHexMeta);
    }
    if (data.containsKey('spine_text_hex')) {
      context.handle(
          _spineTextHexMeta,
          spineTextHex.isAcceptableOrUnknown(
              data['spine_text_hex']!, _spineTextHexMeta));
    } else if (isInserting) {
      context.missing(_spineTextHexMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(_ratingMeta,
          rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta));
    }
    if (data.containsKey('rating_plot')) {
      context.handle(
          _ratingPlotMeta,
          ratingPlot.isAcceptableOrUnknown(
              data['rating_plot']!, _ratingPlotMeta));
    }
    if (data.containsKey('rating_characters')) {
      context.handle(
          _ratingCharactersMeta,
          ratingCharacters.isAcceptableOrUnknown(
              data['rating_characters']!, _ratingCharactersMeta));
    }
    if (data.containsKey('rating_writing')) {
      context.handle(
          _ratingWritingMeta,
          ratingWriting.isAcceptableOrUnknown(
              data['rating_writing']!, _ratingWritingMeta));
    }
    if (data.containsKey('rating_pacing')) {
      context.handle(
          _ratingPacingMeta,
          ratingPacing.isAcceptableOrUnknown(
              data['rating_pacing']!, _ratingPacingMeta));
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
          _lastReadAtMeta,
          lastReadAt.isAcceptableOrUnknown(
              data['last_read_at']!, _lastReadAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      isbn13: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}isbn13']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      subtitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subtitle']),
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      publisher: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}publisher']),
      publishYear: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}publish_year']),
      authors: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}authors'])!,
      pageCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_count'])!,
      format: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}format'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      finishedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}finished_at']),
      seriesName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}series_name']),
      seriesIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}series_index']),
      coverPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cover_path']),
      backCoverPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}back_cover_path']),
      customSpinePath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}custom_spine_path']),
      pdfPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pdf_path']),
      audioPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}audio_path']),
      lastReadPage: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_read_page'])!,
      lastReadParagraphIndex: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_read_paragraph_index']),
      totalDurationMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}total_duration_minutes']),
      listenedDurationMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}listened_duration_minutes']),
      lentAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}lent_at']),
      remindAfterDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}remind_after_days']),
      spineColorHex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}spine_color_hex'])!,
      spineTextHex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}spine_text_hex'])!,
      rating: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rating']),
      ratingPlot: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rating_plot']),
      ratingCharacters: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}rating_characters']),
      ratingWriting: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rating_writing']),
      ratingPacing: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rating_pacing']),
      lastReadAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_read_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }
}

class Book extends DataClass implements Insertable<Book> {
  final String id;
  final String? isbn13;
  final String title;
  final String? subtitle;
  final String? description;
  final String? publisher;
  final String? publishYear;
  final String authors;
  final int pageCount;
  final String format;
  final String status;
  final int? finishedAt;
  final String? seriesName;
  final double? seriesIndex;
  final String? coverPath;
  final String? backCoverPath;
  final String? customSpinePath;
  final String? pdfPath;
  final String? audioPath;
  final int lastReadPage;
  final int? lastReadParagraphIndex;
  final int? totalDurationMinutes;
  final int? listenedDurationMinutes;
  final int? lentAt;
  final int? remindAfterDays;
  final int spineColorHex;
  final int spineTextHex;
  final double? rating;
  final double? ratingPlot;
  final double? ratingCharacters;
  final double? ratingWriting;
  final double? ratingPacing;
  final int? lastReadAt;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const Book(
      {required this.id,
      this.isbn13,
      required this.title,
      this.subtitle,
      this.description,
      this.publisher,
      this.publishYear,
      required this.authors,
      required this.pageCount,
      required this.format,
      required this.status,
      this.finishedAt,
      this.seriesName,
      this.seriesIndex,
      this.coverPath,
      this.backCoverPath,
      this.customSpinePath,
      this.pdfPath,
      this.audioPath,
      required this.lastReadPage,
      this.lastReadParagraphIndex,
      this.totalDurationMinutes,
      this.listenedDurationMinutes,
      this.lentAt,
      this.remindAfterDays,
      required this.spineColorHex,
      required this.spineTextHex,
      this.rating,
      this.ratingPlot,
      this.ratingCharacters,
      this.ratingWriting,
      this.ratingPacing,
      this.lastReadAt,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || isbn13 != null) {
      map['isbn13'] = Variable<String>(isbn13);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || subtitle != null) {
      map['subtitle'] = Variable<String>(subtitle);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || publisher != null) {
      map['publisher'] = Variable<String>(publisher);
    }
    if (!nullToAbsent || publishYear != null) {
      map['publish_year'] = Variable<String>(publishYear);
    }
    map['authors'] = Variable<String>(authors);
    map['page_count'] = Variable<int>(pageCount);
    map['format'] = Variable<String>(format);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(finishedAt);
    }
    if (!nullToAbsent || seriesName != null) {
      map['series_name'] = Variable<String>(seriesName);
    }
    if (!nullToAbsent || seriesIndex != null) {
      map['series_index'] = Variable<double>(seriesIndex);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    if (!nullToAbsent || backCoverPath != null) {
      map['back_cover_path'] = Variable<String>(backCoverPath);
    }
    if (!nullToAbsent || customSpinePath != null) {
      map['custom_spine_path'] = Variable<String>(customSpinePath);
    }
    if (!nullToAbsent || pdfPath != null) {
      map['pdf_path'] = Variable<String>(pdfPath);
    }
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    map['last_read_page'] = Variable<int>(lastReadPage);
    if (!nullToAbsent || lastReadParagraphIndex != null) {
      map['last_read_paragraph_index'] = Variable<int>(lastReadParagraphIndex);
    }
    if (!nullToAbsent || totalDurationMinutes != null) {
      map['total_duration_minutes'] = Variable<int>(totalDurationMinutes);
    }
    if (!nullToAbsent || listenedDurationMinutes != null) {
      map['listened_duration_minutes'] = Variable<int>(listenedDurationMinutes);
    }
    if (!nullToAbsent || lentAt != null) {
      map['lent_at'] = Variable<int>(lentAt);
    }
    if (!nullToAbsent || remindAfterDays != null) {
      map['remind_after_days'] = Variable<int>(remindAfterDays);
    }
    map['spine_color_hex'] = Variable<int>(spineColorHex);
    map['spine_text_hex'] = Variable<int>(spineTextHex);
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<double>(rating);
    }
    if (!nullToAbsent || ratingPlot != null) {
      map['rating_plot'] = Variable<double>(ratingPlot);
    }
    if (!nullToAbsent || ratingCharacters != null) {
      map['rating_characters'] = Variable<double>(ratingCharacters);
    }
    if (!nullToAbsent || ratingWriting != null) {
      map['rating_writing'] = Variable<double>(ratingWriting);
    }
    if (!nullToAbsent || ratingPacing != null) {
      map['rating_pacing'] = Variable<double>(ratingPacing);
    }
    if (!nullToAbsent || lastReadAt != null) {
      map['last_read_at'] = Variable<int>(lastReadAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      isbn13:
          isbn13 == null && nullToAbsent ? const Value.absent() : Value(isbn13),
      title: Value(title),
      subtitle: subtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitle),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      publisher: publisher == null && nullToAbsent
          ? const Value.absent()
          : Value(publisher),
      publishYear: publishYear == null && nullToAbsent
          ? const Value.absent()
          : Value(publishYear),
      authors: Value(authors),
      pageCount: Value(pageCount),
      format: Value(format),
      status: Value(status),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      seriesName: seriesName == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesName),
      seriesIndex: seriesIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesIndex),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      backCoverPath: backCoverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(backCoverPath),
      customSpinePath: customSpinePath == null && nullToAbsent
          ? const Value.absent()
          : Value(customSpinePath),
      pdfPath: pdfPath == null && nullToAbsent
          ? const Value.absent()
          : Value(pdfPath),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      lastReadPage: Value(lastReadPage),
      lastReadParagraphIndex: lastReadParagraphIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadParagraphIndex),
      totalDurationMinutes: totalDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(totalDurationMinutes),
      listenedDurationMinutes: listenedDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(listenedDurationMinutes),
      lentAt:
          lentAt == null && nullToAbsent ? const Value.absent() : Value(lentAt),
      remindAfterDays: remindAfterDays == null && nullToAbsent
          ? const Value.absent()
          : Value(remindAfterDays),
      spineColorHex: Value(spineColorHex),
      spineTextHex: Value(spineTextHex),
      rating:
          rating == null && nullToAbsent ? const Value.absent() : Value(rating),
      ratingPlot: ratingPlot == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingPlot),
      ratingCharacters: ratingCharacters == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingCharacters),
      ratingWriting: ratingWriting == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingWriting),
      ratingPacing: ratingPacing == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingPacing),
      lastReadAt: lastReadAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Book.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      id: serializer.fromJson<String>(json['id']),
      isbn13: serializer.fromJson<String?>(json['isbn13']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String?>(json['subtitle']),
      description: serializer.fromJson<String?>(json['description']),
      publisher: serializer.fromJson<String?>(json['publisher']),
      publishYear: serializer.fromJson<String?>(json['publishYear']),
      authors: serializer.fromJson<String>(json['authors']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      format: serializer.fromJson<String>(json['format']),
      status: serializer.fromJson<String>(json['status']),
      finishedAt: serializer.fromJson<int?>(json['finishedAt']),
      seriesName: serializer.fromJson<String?>(json['seriesName']),
      seriesIndex: serializer.fromJson<double?>(json['seriesIndex']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      backCoverPath: serializer.fromJson<String?>(json['backCoverPath']),
      customSpinePath: serializer.fromJson<String?>(json['customSpinePath']),
      pdfPath: serializer.fromJson<String?>(json['pdfPath']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      lastReadPage: serializer.fromJson<int>(json['lastReadPage']),
      lastReadParagraphIndex:
          serializer.fromJson<int?>(json['lastReadParagraphIndex']),
      totalDurationMinutes:
          serializer.fromJson<int?>(json['totalDurationMinutes']),
      listenedDurationMinutes:
          serializer.fromJson<int?>(json['listenedDurationMinutes']),
      lentAt: serializer.fromJson<int?>(json['lentAt']),
      remindAfterDays: serializer.fromJson<int?>(json['remindAfterDays']),
      spineColorHex: serializer.fromJson<int>(json['spineColorHex']),
      spineTextHex: serializer.fromJson<int>(json['spineTextHex']),
      rating: serializer.fromJson<double?>(json['rating']),
      ratingPlot: serializer.fromJson<double?>(json['ratingPlot']),
      ratingCharacters: serializer.fromJson<double?>(json['ratingCharacters']),
      ratingWriting: serializer.fromJson<double?>(json['ratingWriting']),
      ratingPacing: serializer.fromJson<double?>(json['ratingPacing']),
      lastReadAt: serializer.fromJson<int?>(json['lastReadAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'isbn13': serializer.toJson<String?>(isbn13),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String?>(subtitle),
      'description': serializer.toJson<String?>(description),
      'publisher': serializer.toJson<String?>(publisher),
      'publishYear': serializer.toJson<String?>(publishYear),
      'authors': serializer.toJson<String>(authors),
      'pageCount': serializer.toJson<int>(pageCount),
      'format': serializer.toJson<String>(format),
      'status': serializer.toJson<String>(status),
      'finishedAt': serializer.toJson<int?>(finishedAt),
      'seriesName': serializer.toJson<String?>(seriesName),
      'seriesIndex': serializer.toJson<double?>(seriesIndex),
      'coverPath': serializer.toJson<String?>(coverPath),
      'backCoverPath': serializer.toJson<String?>(backCoverPath),
      'customSpinePath': serializer.toJson<String?>(customSpinePath),
      'pdfPath': serializer.toJson<String?>(pdfPath),
      'audioPath': serializer.toJson<String?>(audioPath),
      'lastReadPage': serializer.toJson<int>(lastReadPage),
      'lastReadParagraphIndex': serializer.toJson<int?>(lastReadParagraphIndex),
      'totalDurationMinutes': serializer.toJson<int?>(totalDurationMinutes),
      'listenedDurationMinutes':
          serializer.toJson<int?>(listenedDurationMinutes),
      'lentAt': serializer.toJson<int?>(lentAt),
      'remindAfterDays': serializer.toJson<int?>(remindAfterDays),
      'spineColorHex': serializer.toJson<int>(spineColorHex),
      'spineTextHex': serializer.toJson<int>(spineTextHex),
      'rating': serializer.toJson<double?>(rating),
      'ratingPlot': serializer.toJson<double?>(ratingPlot),
      'ratingCharacters': serializer.toJson<double?>(ratingCharacters),
      'ratingWriting': serializer.toJson<double?>(ratingWriting),
      'ratingPacing': serializer.toJson<double?>(ratingPacing),
      'lastReadAt': serializer.toJson<int?>(lastReadAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Book copyWith(
          {String? id,
          Value<String?> isbn13 = const Value.absent(),
          String? title,
          Value<String?> subtitle = const Value.absent(),
          Value<String?> description = const Value.absent(),
          Value<String?> publisher = const Value.absent(),
          Value<String?> publishYear = const Value.absent(),
          String? authors,
          int? pageCount,
          String? format,
          String? status,
          Value<int?> finishedAt = const Value.absent(),
          Value<String?> seriesName = const Value.absent(),
          Value<double?> seriesIndex = const Value.absent(),
          Value<String?> coverPath = const Value.absent(),
          Value<String?> backCoverPath = const Value.absent(),
          Value<String?> customSpinePath = const Value.absent(),
          Value<String?> pdfPath = const Value.absent(),
          Value<String?> audioPath = const Value.absent(),
          int? lastReadPage,
          Value<int?> lastReadParagraphIndex = const Value.absent(),
          Value<int?> totalDurationMinutes = const Value.absent(),
          Value<int?> listenedDurationMinutes = const Value.absent(),
          Value<int?> lentAt = const Value.absent(),
          Value<int?> remindAfterDays = const Value.absent(),
          int? spineColorHex,
          int? spineTextHex,
          Value<double?> rating = const Value.absent(),
          Value<double?> ratingPlot = const Value.absent(),
          Value<double?> ratingCharacters = const Value.absent(),
          Value<double?> ratingWriting = const Value.absent(),
          Value<double?> ratingPacing = const Value.absent(),
          Value<int?> lastReadAt = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          Value<int?> deletedAt = const Value.absent()}) =>
      Book(
        id: id ?? this.id,
        isbn13: isbn13.present ? isbn13.value : this.isbn13,
        title: title ?? this.title,
        subtitle: subtitle.present ? subtitle.value : this.subtitle,
        description: description.present ? description.value : this.description,
        publisher: publisher.present ? publisher.value : this.publisher,
        publishYear: publishYear.present ? publishYear.value : this.publishYear,
        authors: authors ?? this.authors,
        pageCount: pageCount ?? this.pageCount,
        format: format ?? this.format,
        status: status ?? this.status,
        finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
        seriesName: seriesName.present ? seriesName.value : this.seriesName,
        seriesIndex: seriesIndex.present ? seriesIndex.value : this.seriesIndex,
        coverPath: coverPath.present ? coverPath.value : this.coverPath,
        backCoverPath:
            backCoverPath.present ? backCoverPath.value : this.backCoverPath,
        customSpinePath: customSpinePath.present
            ? customSpinePath.value
            : this.customSpinePath,
        pdfPath: pdfPath.present ? pdfPath.value : this.pdfPath,
        audioPath: audioPath.present ? audioPath.value : this.audioPath,
        lastReadPage: lastReadPage ?? this.lastReadPage,
        lastReadParagraphIndex: lastReadParagraphIndex.present
            ? lastReadParagraphIndex.value
            : this.lastReadParagraphIndex,
        totalDurationMinutes: totalDurationMinutes.present
            ? totalDurationMinutes.value
            : this.totalDurationMinutes,
        listenedDurationMinutes: listenedDurationMinutes.present
            ? listenedDurationMinutes.value
            : this.listenedDurationMinutes,
        lentAt: lentAt.present ? lentAt.value : this.lentAt,
        remindAfterDays: remindAfterDays.present
            ? remindAfterDays.value
            : this.remindAfterDays,
        spineColorHex: spineColorHex ?? this.spineColorHex,
        spineTextHex: spineTextHex ?? this.spineTextHex,
        rating: rating.present ? rating.value : this.rating,
        ratingPlot: ratingPlot.present ? ratingPlot.value : this.ratingPlot,
        ratingCharacters: ratingCharacters.present
            ? ratingCharacters.value
            : this.ratingCharacters,
        ratingWriting:
            ratingWriting.present ? ratingWriting.value : this.ratingWriting,
        ratingPacing:
            ratingPacing.present ? ratingPacing.value : this.ratingPacing,
        lastReadAt: lastReadAt.present ? lastReadAt.value : this.lastReadAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      id: data.id.present ? data.id.value : this.id,
      isbn13: data.isbn13.present ? data.isbn13.value : this.isbn13,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      description:
          data.description.present ? data.description.value : this.description,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      publishYear:
          data.publishYear.present ? data.publishYear.value : this.publishYear,
      authors: data.authors.present ? data.authors.value : this.authors,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      format: data.format.present ? data.format.value : this.format,
      status: data.status.present ? data.status.value : this.status,
      finishedAt:
          data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
      seriesName:
          data.seriesName.present ? data.seriesName.value : this.seriesName,
      seriesIndex:
          data.seriesIndex.present ? data.seriesIndex.value : this.seriesIndex,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      backCoverPath: data.backCoverPath.present
          ? data.backCoverPath.value
          : this.backCoverPath,
      customSpinePath: data.customSpinePath.present
          ? data.customSpinePath.value
          : this.customSpinePath,
      pdfPath: data.pdfPath.present ? data.pdfPath.value : this.pdfPath,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      lastReadPage: data.lastReadPage.present
          ? data.lastReadPage.value
          : this.lastReadPage,
      lastReadParagraphIndex: data.lastReadParagraphIndex.present
          ? data.lastReadParagraphIndex.value
          : this.lastReadParagraphIndex,
      totalDurationMinutes: data.totalDurationMinutes.present
          ? data.totalDurationMinutes.value
          : this.totalDurationMinutes,
      listenedDurationMinutes: data.listenedDurationMinutes.present
          ? data.listenedDurationMinutes.value
          : this.listenedDurationMinutes,
      lentAt: data.lentAt.present ? data.lentAt.value : this.lentAt,
      remindAfterDays: data.remindAfterDays.present
          ? data.remindAfterDays.value
          : this.remindAfterDays,
      spineColorHex: data.spineColorHex.present
          ? data.spineColorHex.value
          : this.spineColorHex,
      spineTextHex: data.spineTextHex.present
          ? data.spineTextHex.value
          : this.spineTextHex,
      rating: data.rating.present ? data.rating.value : this.rating,
      ratingPlot:
          data.ratingPlot.present ? data.ratingPlot.value : this.ratingPlot,
      ratingCharacters: data.ratingCharacters.present
          ? data.ratingCharacters.value
          : this.ratingCharacters,
      ratingWriting: data.ratingWriting.present
          ? data.ratingWriting.value
          : this.ratingWriting,
      ratingPacing: data.ratingPacing.present
          ? data.ratingPacing.value
          : this.ratingPacing,
      lastReadAt:
          data.lastReadAt.present ? data.lastReadAt.value : this.lastReadAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('id: $id, ')
          ..write('isbn13: $isbn13, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('description: $description, ')
          ..write('publisher: $publisher, ')
          ..write('publishYear: $publishYear, ')
          ..write('authors: $authors, ')
          ..write('pageCount: $pageCount, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('seriesName: $seriesName, ')
          ..write('seriesIndex: $seriesIndex, ')
          ..write('coverPath: $coverPath, ')
          ..write('backCoverPath: $backCoverPath, ')
          ..write('customSpinePath: $customSpinePath, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('audioPath: $audioPath, ')
          ..write('lastReadPage: $lastReadPage, ')
          ..write('lastReadParagraphIndex: $lastReadParagraphIndex, ')
          ..write('totalDurationMinutes: $totalDurationMinutes, ')
          ..write('listenedDurationMinutes: $listenedDurationMinutes, ')
          ..write('lentAt: $lentAt, ')
          ..write('remindAfterDays: $remindAfterDays, ')
          ..write('spineColorHex: $spineColorHex, ')
          ..write('spineTextHex: $spineTextHex, ')
          ..write('rating: $rating, ')
          ..write('ratingPlot: $ratingPlot, ')
          ..write('ratingCharacters: $ratingCharacters, ')
          ..write('ratingWriting: $ratingWriting, ')
          ..write('ratingPacing: $ratingPacing, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        isbn13,
        title,
        subtitle,
        description,
        publisher,
        publishYear,
        authors,
        pageCount,
        format,
        status,
        finishedAt,
        seriesName,
        seriesIndex,
        coverPath,
        backCoverPath,
        customSpinePath,
        pdfPath,
        audioPath,
        lastReadPage,
        lastReadParagraphIndex,
        totalDurationMinutes,
        listenedDurationMinutes,
        lentAt,
        remindAfterDays,
        spineColorHex,
        spineTextHex,
        rating,
        ratingPlot,
        ratingCharacters,
        ratingWriting,
        ratingPacing,
        lastReadAt,
        createdAt,
        updatedAt,
        deletedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.id == this.id &&
          other.isbn13 == this.isbn13 &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.description == this.description &&
          other.publisher == this.publisher &&
          other.publishYear == this.publishYear &&
          other.authors == this.authors &&
          other.pageCount == this.pageCount &&
          other.format == this.format &&
          other.status == this.status &&
          other.finishedAt == this.finishedAt &&
          other.seriesName == this.seriesName &&
          other.seriesIndex == this.seriesIndex &&
          other.coverPath == this.coverPath &&
          other.backCoverPath == this.backCoverPath &&
          other.customSpinePath == this.customSpinePath &&
          other.pdfPath == this.pdfPath &&
          other.audioPath == this.audioPath &&
          other.lastReadPage == this.lastReadPage &&
          other.lastReadParagraphIndex == this.lastReadParagraphIndex &&
          other.totalDurationMinutes == this.totalDurationMinutes &&
          other.listenedDurationMinutes == this.listenedDurationMinutes &&
          other.lentAt == this.lentAt &&
          other.remindAfterDays == this.remindAfterDays &&
          other.spineColorHex == this.spineColorHex &&
          other.spineTextHex == this.spineTextHex &&
          other.rating == this.rating &&
          other.ratingPlot == this.ratingPlot &&
          other.ratingCharacters == this.ratingCharacters &&
          other.ratingWriting == this.ratingWriting &&
          other.ratingPacing == this.ratingPacing &&
          other.lastReadAt == this.lastReadAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<String> id;
  final Value<String?> isbn13;
  final Value<String> title;
  final Value<String?> subtitle;
  final Value<String?> description;
  final Value<String?> publisher;
  final Value<String?> publishYear;
  final Value<String> authors;
  final Value<int> pageCount;
  final Value<String> format;
  final Value<String> status;
  final Value<int?> finishedAt;
  final Value<String?> seriesName;
  final Value<double?> seriesIndex;
  final Value<String?> coverPath;
  final Value<String?> backCoverPath;
  final Value<String?> customSpinePath;
  final Value<String?> pdfPath;
  final Value<String?> audioPath;
  final Value<int> lastReadPage;
  final Value<int?> lastReadParagraphIndex;
  final Value<int?> totalDurationMinutes;
  final Value<int?> listenedDurationMinutes;
  final Value<int?> lentAt;
  final Value<int?> remindAfterDays;
  final Value<int> spineColorHex;
  final Value<int> spineTextHex;
  final Value<double?> rating;
  final Value<double?> ratingPlot;
  final Value<double?> ratingCharacters;
  final Value<double?> ratingWriting;
  final Value<double?> ratingPacing;
  final Value<int?> lastReadAt;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.isbn13 = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.description = const Value.absent(),
    this.publisher = const Value.absent(),
    this.publishYear = const Value.absent(),
    this.authors = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.format = const Value.absent(),
    this.status = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.seriesName = const Value.absent(),
    this.seriesIndex = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.backCoverPath = const Value.absent(),
    this.customSpinePath = const Value.absent(),
    this.pdfPath = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.lastReadPage = const Value.absent(),
    this.lastReadParagraphIndex = const Value.absent(),
    this.totalDurationMinutes = const Value.absent(),
    this.listenedDurationMinutes = const Value.absent(),
    this.lentAt = const Value.absent(),
    this.remindAfterDays = const Value.absent(),
    this.spineColorHex = const Value.absent(),
    this.spineTextHex = const Value.absent(),
    this.rating = const Value.absent(),
    this.ratingPlot = const Value.absent(),
    this.ratingCharacters = const Value.absent(),
    this.ratingWriting = const Value.absent(),
    this.ratingPacing = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BooksCompanion.insert({
    required String id,
    this.isbn13 = const Value.absent(),
    required String title,
    this.subtitle = const Value.absent(),
    this.description = const Value.absent(),
    this.publisher = const Value.absent(),
    this.publishYear = const Value.absent(),
    required String authors,
    this.pageCount = const Value.absent(),
    this.format = const Value.absent(),
    required String status,
    this.finishedAt = const Value.absent(),
    this.seriesName = const Value.absent(),
    this.seriesIndex = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.backCoverPath = const Value.absent(),
    this.customSpinePath = const Value.absent(),
    this.pdfPath = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.lastReadPage = const Value.absent(),
    this.lastReadParagraphIndex = const Value.absent(),
    this.totalDurationMinutes = const Value.absent(),
    this.listenedDurationMinutes = const Value.absent(),
    this.lentAt = const Value.absent(),
    this.remindAfterDays = const Value.absent(),
    required int spineColorHex,
    required int spineTextHex,
    this.rating = const Value.absent(),
    this.ratingPlot = const Value.absent(),
    this.ratingCharacters = const Value.absent(),
    this.ratingWriting = const Value.absent(),
    this.ratingPacing = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        authors = Value(authors),
        status = Value(status),
        spineColorHex = Value(spineColorHex),
        spineTextHex = Value(spineTextHex),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Book> custom({
    Expression<String>? id,
    Expression<String>? isbn13,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? description,
    Expression<String>? publisher,
    Expression<String>? publishYear,
    Expression<String>? authors,
    Expression<int>? pageCount,
    Expression<String>? format,
    Expression<String>? status,
    Expression<int>? finishedAt,
    Expression<String>? seriesName,
    Expression<double>? seriesIndex,
    Expression<String>? coverPath,
    Expression<String>? backCoverPath,
    Expression<String>? customSpinePath,
    Expression<String>? pdfPath,
    Expression<String>? audioPath,
    Expression<int>? lastReadPage,
    Expression<int>? lastReadParagraphIndex,
    Expression<int>? totalDurationMinutes,
    Expression<int>? listenedDurationMinutes,
    Expression<int>? lentAt,
    Expression<int>? remindAfterDays,
    Expression<int>? spineColorHex,
    Expression<int>? spineTextHex,
    Expression<double>? rating,
    Expression<double>? ratingPlot,
    Expression<double>? ratingCharacters,
    Expression<double>? ratingWriting,
    Expression<double>? ratingPacing,
    Expression<int>? lastReadAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isbn13 != null) 'isbn13': isbn13,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (description != null) 'description': description,
      if (publisher != null) 'publisher': publisher,
      if (publishYear != null) 'publish_year': publishYear,
      if (authors != null) 'authors': authors,
      if (pageCount != null) 'page_count': pageCount,
      if (format != null) 'format': format,
      if (status != null) 'status': status,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (seriesName != null) 'series_name': seriesName,
      if (seriesIndex != null) 'series_index': seriesIndex,
      if (coverPath != null) 'cover_path': coverPath,
      if (backCoverPath != null) 'back_cover_path': backCoverPath,
      if (customSpinePath != null) 'custom_spine_path': customSpinePath,
      if (pdfPath != null) 'pdf_path': pdfPath,
      if (audioPath != null) 'audio_path': audioPath,
      if (lastReadPage != null) 'last_read_page': lastReadPage,
      if (lastReadParagraphIndex != null)
        'last_read_paragraph_index': lastReadParagraphIndex,
      if (totalDurationMinutes != null)
        'total_duration_minutes': totalDurationMinutes,
      if (listenedDurationMinutes != null)
        'listened_duration_minutes': listenedDurationMinutes,
      if (lentAt != null) 'lent_at': lentAt,
      if (remindAfterDays != null) 'remind_after_days': remindAfterDays,
      if (spineColorHex != null) 'spine_color_hex': spineColorHex,
      if (spineTextHex != null) 'spine_text_hex': spineTextHex,
      if (rating != null) 'rating': rating,
      if (ratingPlot != null) 'rating_plot': ratingPlot,
      if (ratingCharacters != null) 'rating_characters': ratingCharacters,
      if (ratingWriting != null) 'rating_writing': ratingWriting,
      if (ratingPacing != null) 'rating_pacing': ratingPacing,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BooksCompanion copyWith(
      {Value<String>? id,
      Value<String?>? isbn13,
      Value<String>? title,
      Value<String?>? subtitle,
      Value<String?>? description,
      Value<String?>? publisher,
      Value<String?>? publishYear,
      Value<String>? authors,
      Value<int>? pageCount,
      Value<String>? format,
      Value<String>? status,
      Value<int?>? finishedAt,
      Value<String?>? seriesName,
      Value<double?>? seriesIndex,
      Value<String?>? coverPath,
      Value<String?>? backCoverPath,
      Value<String?>? customSpinePath,
      Value<String?>? pdfPath,
      Value<String?>? audioPath,
      Value<int>? lastReadPage,
      Value<int?>? lastReadParagraphIndex,
      Value<int?>? totalDurationMinutes,
      Value<int?>? listenedDurationMinutes,
      Value<int?>? lentAt,
      Value<int?>? remindAfterDays,
      Value<int>? spineColorHex,
      Value<int>? spineTextHex,
      Value<double?>? rating,
      Value<double?>? ratingPlot,
      Value<double?>? ratingCharacters,
      Value<double?>? ratingWriting,
      Value<double?>? ratingPacing,
      Value<int?>? lastReadAt,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int?>? deletedAt,
      Value<int>? rowid}) {
    return BooksCompanion(
      id: id ?? this.id,
      isbn13: isbn13 ?? this.isbn13,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      publisher: publisher ?? this.publisher,
      publishYear: publishYear ?? this.publishYear,
      authors: authors ?? this.authors,
      pageCount: pageCount ?? this.pageCount,
      format: format ?? this.format,
      status: status ?? this.status,
      finishedAt: finishedAt ?? this.finishedAt,
      seriesName: seriesName ?? this.seriesName,
      seriesIndex: seriesIndex ?? this.seriesIndex,
      coverPath: coverPath ?? this.coverPath,
      backCoverPath: backCoverPath ?? this.backCoverPath,
      customSpinePath: customSpinePath ?? this.customSpinePath,
      pdfPath: pdfPath ?? this.pdfPath,
      audioPath: audioPath ?? this.audioPath,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      lastReadParagraphIndex:
          lastReadParagraphIndex ?? this.lastReadParagraphIndex,
      totalDurationMinutes: totalDurationMinutes ?? this.totalDurationMinutes,
      listenedDurationMinutes:
          listenedDurationMinutes ?? this.listenedDurationMinutes,
      lentAt: lentAt ?? this.lentAt,
      remindAfterDays: remindAfterDays ?? this.remindAfterDays,
      spineColorHex: spineColorHex ?? this.spineColorHex,
      spineTextHex: spineTextHex ?? this.spineTextHex,
      rating: rating ?? this.rating,
      ratingPlot: ratingPlot ?? this.ratingPlot,
      ratingCharacters: ratingCharacters ?? this.ratingCharacters,
      ratingWriting: ratingWriting ?? this.ratingWriting,
      ratingPacing: ratingPacing ?? this.ratingPacing,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (isbn13.present) {
      map['isbn13'] = Variable<String>(isbn13.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (publishYear.present) {
      map['publish_year'] = Variable<String>(publishYear.value);
    }
    if (authors.present) {
      map['authors'] = Variable<String>(authors.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(finishedAt.value);
    }
    if (seriesName.present) {
      map['series_name'] = Variable<String>(seriesName.value);
    }
    if (seriesIndex.present) {
      map['series_index'] = Variable<double>(seriesIndex.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (backCoverPath.present) {
      map['back_cover_path'] = Variable<String>(backCoverPath.value);
    }
    if (customSpinePath.present) {
      map['custom_spine_path'] = Variable<String>(customSpinePath.value);
    }
    if (pdfPath.present) {
      map['pdf_path'] = Variable<String>(pdfPath.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (lastReadPage.present) {
      map['last_read_page'] = Variable<int>(lastReadPage.value);
    }
    if (lastReadParagraphIndex.present) {
      map['last_read_paragraph_index'] =
          Variable<int>(lastReadParagraphIndex.value);
    }
    if (totalDurationMinutes.present) {
      map['total_duration_minutes'] = Variable<int>(totalDurationMinutes.value);
    }
    if (listenedDurationMinutes.present) {
      map['listened_duration_minutes'] =
          Variable<int>(listenedDurationMinutes.value);
    }
    if (lentAt.present) {
      map['lent_at'] = Variable<int>(lentAt.value);
    }
    if (remindAfterDays.present) {
      map['remind_after_days'] = Variable<int>(remindAfterDays.value);
    }
    if (spineColorHex.present) {
      map['spine_color_hex'] = Variable<int>(spineColorHex.value);
    }
    if (spineTextHex.present) {
      map['spine_text_hex'] = Variable<int>(spineTextHex.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (ratingPlot.present) {
      map['rating_plot'] = Variable<double>(ratingPlot.value);
    }
    if (ratingCharacters.present) {
      map['rating_characters'] = Variable<double>(ratingCharacters.value);
    }
    if (ratingWriting.present) {
      map['rating_writing'] = Variable<double>(ratingWriting.value);
    }
    if (ratingPacing.present) {
      map['rating_pacing'] = Variable<double>(ratingPacing.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<int>(lastReadAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('isbn13: $isbn13, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('description: $description, ')
          ..write('publisher: $publisher, ')
          ..write('publishYear: $publishYear, ')
          ..write('authors: $authors, ')
          ..write('pageCount: $pageCount, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('seriesName: $seriesName, ')
          ..write('seriesIndex: $seriesIndex, ')
          ..write('coverPath: $coverPath, ')
          ..write('backCoverPath: $backCoverPath, ')
          ..write('customSpinePath: $customSpinePath, ')
          ..write('pdfPath: $pdfPath, ')
          ..write('audioPath: $audioPath, ')
          ..write('lastReadPage: $lastReadPage, ')
          ..write('lastReadParagraphIndex: $lastReadParagraphIndex, ')
          ..write('totalDurationMinutes: $totalDurationMinutes, ')
          ..write('listenedDurationMinutes: $listenedDurationMinutes, ')
          ..write('lentAt: $lentAt, ')
          ..write('remindAfterDays: $remindAfterDays, ')
          ..write('spineColorHex: $spineColorHex, ')
          ..write('spineTextHex: $spineTextHex, ')
          ..write('rating: $rating, ')
          ..write('ratingPlot: $ratingPlot, ')
          ..write('ratingCharacters: $ratingCharacters, ')
          ..write('ratingWriting: $ratingWriting, ')
          ..write('ratingPacing: $ratingPacing, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShelvesTable extends Shelves with TableInfo<$ShelvesTable, Shelf> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShelvesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _woodThemeIdMeta =
      const VerificationMeta('woodThemeId');
  @override
  late final GeneratedColumn<String> woodThemeId = GeneratedColumn<String>(
      'wood_theme_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('oak'));
  static const VerificationMeta _wallThemeIdMeta =
      const VerificationMeta('wallThemeId');
  @override
  late final GeneratedColumn<String> wallThemeId = GeneratedColumn<String>(
      'wall_theme_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('warm_cream'));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        woodThemeId,
        wallThemeId,
        sortOrder,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shelves';
  @override
  VerificationContext validateIntegrity(Insertable<Shelf> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('wood_theme_id')) {
      context.handle(
          _woodThemeIdMeta,
          woodThemeId.isAcceptableOrUnknown(
              data['wood_theme_id']!, _woodThemeIdMeta));
    }
    if (data.containsKey('wall_theme_id')) {
      context.handle(
          _wallThemeIdMeta,
          wallThemeId.isAcceptableOrUnknown(
              data['wall_theme_id']!, _wallThemeIdMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Shelf map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Shelf(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      woodThemeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wood_theme_id'])!,
      wallThemeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wall_theme_id'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $ShelvesTable createAlias(String alias) {
    return $ShelvesTable(attachedDatabase, alias);
  }
}

class Shelf extends DataClass implements Insertable<Shelf> {
  final String id;
  final String name;
  final String woodThemeId;
  final String wallThemeId;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const Shelf(
      {required this.id,
      required this.name,
      required this.woodThemeId,
      required this.wallThemeId,
      required this.sortOrder,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['wood_theme_id'] = Variable<String>(woodThemeId);
    map['wall_theme_id'] = Variable<String>(wallThemeId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  ShelvesCompanion toCompanion(bool nullToAbsent) {
    return ShelvesCompanion(
      id: Value(id),
      name: Value(name),
      woodThemeId: Value(woodThemeId),
      wallThemeId: Value(wallThemeId),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Shelf.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Shelf(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      woodThemeId: serializer.fromJson<String>(json['woodThemeId']),
      wallThemeId: serializer.fromJson<String>(json['wallThemeId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'woodThemeId': serializer.toJson<String>(woodThemeId),
      'wallThemeId': serializer.toJson<String>(wallThemeId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Shelf copyWith(
          {String? id,
          String? name,
          String? woodThemeId,
          String? wallThemeId,
          int? sortOrder,
          int? createdAt,
          int? updatedAt,
          Value<int?> deletedAt = const Value.absent()}) =>
      Shelf(
        id: id ?? this.id,
        name: name ?? this.name,
        woodThemeId: woodThemeId ?? this.woodThemeId,
        wallThemeId: wallThemeId ?? this.wallThemeId,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  Shelf copyWithCompanion(ShelvesCompanion data) {
    return Shelf(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      woodThemeId:
          data.woodThemeId.present ? data.woodThemeId.value : this.woodThemeId,
      wallThemeId:
          data.wallThemeId.present ? data.wallThemeId.value : this.wallThemeId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Shelf(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('woodThemeId: $woodThemeId, ')
          ..write('wallThemeId: $wallThemeId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, woodThemeId, wallThemeId, sortOrder,
      createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Shelf &&
          other.id == this.id &&
          other.name == this.name &&
          other.woodThemeId == this.woodThemeId &&
          other.wallThemeId == this.wallThemeId &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ShelvesCompanion extends UpdateCompanion<Shelf> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> woodThemeId;
  final Value<String> wallThemeId;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const ShelvesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.woodThemeId = const Value.absent(),
    this.wallThemeId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShelvesCompanion.insert({
    required String id,
    required String name,
    this.woodThemeId = const Value.absent(),
    this.wallThemeId = const Value.absent(),
    required int sortOrder,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        sortOrder = Value(sortOrder);
  static Insertable<Shelf> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? woodThemeId,
    Expression<String>? wallThemeId,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (woodThemeId != null) 'wood_theme_id': woodThemeId,
      if (wallThemeId != null) 'wall_theme_id': wallThemeId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShelvesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? woodThemeId,
      Value<String>? wallThemeId,
      Value<int>? sortOrder,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int?>? deletedAt,
      Value<int>? rowid}) {
    return ShelvesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      woodThemeId: woodThemeId ?? this.woodThemeId,
      wallThemeId: wallThemeId ?? this.wallThemeId,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (woodThemeId.present) {
      map['wood_theme_id'] = Variable<String>(woodThemeId.value);
    }
    if (wallThemeId.present) {
      map['wall_theme_id'] = Variable<String>(wallThemeId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShelvesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('woodThemeId: $woodThemeId, ')
          ..write('wallThemeId: $wallThemeId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShelfItemsTable extends ShelfItems
    with TableInfo<$ShelfItemsTable, ShelfItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShelfItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _shelfIdMeta =
      const VerificationMeta('shelfId');
  @override
  late final GeneratedColumn<String> shelfId = GeneratedColumn<String>(
      'shelf_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shelves (id) ON DELETE CASCADE'));
  static const VerificationMeta _itemTypeMeta =
      const VerificationMeta('itemType');
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
      'item_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
      'book_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _propAssetIdMeta =
      const VerificationMeta('propAssetId');
  @override
  late final GeneratedColumn<String> propAssetId = GeneratedColumn<String>(
      'prop_asset_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _displayModeMeta =
      const VerificationMeta('displayMode');
  @override
  late final GeneratedColumn<String> displayMode = GeneratedColumn<String>(
      'display_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('spine'));
  static const VerificationMeta _positionIndexMeta =
      const VerificationMeta('positionIndex');
  @override
  late final GeneratedColumn<int> positionIndex = GeneratedColumn<int>(
      'position_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, shelfId, itemType, bookId, propAssetId, displayMode, positionIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shelf_items';
  @override
  VerificationContext validateIntegrity(Insertable<ShelfItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shelf_id')) {
      context.handle(_shelfIdMeta,
          shelfId.isAcceptableOrUnknown(data['shelf_id']!, _shelfIdMeta));
    } else if (isInserting) {
      context.missing(_shelfIdMeta);
    }
    if (data.containsKey('item_type')) {
      context.handle(_itemTypeMeta,
          itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta));
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    }
    if (data.containsKey('prop_asset_id')) {
      context.handle(
          _propAssetIdMeta,
          propAssetId.isAcceptableOrUnknown(
              data['prop_asset_id']!, _propAssetIdMeta));
    }
    if (data.containsKey('display_mode')) {
      context.handle(
          _displayModeMeta,
          displayMode.isAcceptableOrUnknown(
              data['display_mode']!, _displayModeMeta));
    }
    if (data.containsKey('position_index')) {
      context.handle(
          _positionIndexMeta,
          positionIndex.isAcceptableOrUnknown(
              data['position_index']!, _positionIndexMeta));
    } else if (isInserting) {
      context.missing(_positionIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShelfItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShelfItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      shelfId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shelf_id'])!,
      itemType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item_type'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}book_id']),
      propAssetId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prop_asset_id']),
      displayMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_mode'])!,
      positionIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position_index'])!,
    );
  }

  @override
  $ShelfItemsTable createAlias(String alias) {
    return $ShelfItemsTable(attachedDatabase, alias);
  }
}

class ShelfItem extends DataClass implements Insertable<ShelfItem> {
  final String id;
  final String shelfId;
  final String itemType;
  final String? bookId;
  final String? propAssetId;
  final String displayMode;
  final int positionIndex;
  const ShelfItem(
      {required this.id,
      required this.shelfId,
      required this.itemType,
      this.bookId,
      this.propAssetId,
      required this.displayMode,
      required this.positionIndex});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shelf_id'] = Variable<String>(shelfId);
    map['item_type'] = Variable<String>(itemType);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<String>(bookId);
    }
    if (!nullToAbsent || propAssetId != null) {
      map['prop_asset_id'] = Variable<String>(propAssetId);
    }
    map['display_mode'] = Variable<String>(displayMode);
    map['position_index'] = Variable<int>(positionIndex);
    return map;
  }

  ShelfItemsCompanion toCompanion(bool nullToAbsent) {
    return ShelfItemsCompanion(
      id: Value(id),
      shelfId: Value(shelfId),
      itemType: Value(itemType),
      bookId:
          bookId == null && nullToAbsent ? const Value.absent() : Value(bookId),
      propAssetId: propAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(propAssetId),
      displayMode: Value(displayMode),
      positionIndex: Value(positionIndex),
    );
  }

  factory ShelfItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShelfItem(
      id: serializer.fromJson<String>(json['id']),
      shelfId: serializer.fromJson<String>(json['shelfId']),
      itemType: serializer.fromJson<String>(json['itemType']),
      bookId: serializer.fromJson<String?>(json['bookId']),
      propAssetId: serializer.fromJson<String?>(json['propAssetId']),
      displayMode: serializer.fromJson<String>(json['displayMode']),
      positionIndex: serializer.fromJson<int>(json['positionIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shelfId': serializer.toJson<String>(shelfId),
      'itemType': serializer.toJson<String>(itemType),
      'bookId': serializer.toJson<String?>(bookId),
      'propAssetId': serializer.toJson<String?>(propAssetId),
      'displayMode': serializer.toJson<String>(displayMode),
      'positionIndex': serializer.toJson<int>(positionIndex),
    };
  }

  ShelfItem copyWith(
          {String? id,
          String? shelfId,
          String? itemType,
          Value<String?> bookId = const Value.absent(),
          Value<String?> propAssetId = const Value.absent(),
          String? displayMode,
          int? positionIndex}) =>
      ShelfItem(
        id: id ?? this.id,
        shelfId: shelfId ?? this.shelfId,
        itemType: itemType ?? this.itemType,
        bookId: bookId.present ? bookId.value : this.bookId,
        propAssetId: propAssetId.present ? propAssetId.value : this.propAssetId,
        displayMode: displayMode ?? this.displayMode,
        positionIndex: positionIndex ?? this.positionIndex,
      );
  ShelfItem copyWithCompanion(ShelfItemsCompanion data) {
    return ShelfItem(
      id: data.id.present ? data.id.value : this.id,
      shelfId: data.shelfId.present ? data.shelfId.value : this.shelfId,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      propAssetId:
          data.propAssetId.present ? data.propAssetId.value : this.propAssetId,
      displayMode:
          data.displayMode.present ? data.displayMode.value : this.displayMode,
      positionIndex: data.positionIndex.present
          ? data.positionIndex.value
          : this.positionIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShelfItem(')
          ..write('id: $id, ')
          ..write('shelfId: $shelfId, ')
          ..write('itemType: $itemType, ')
          ..write('bookId: $bookId, ')
          ..write('propAssetId: $propAssetId, ')
          ..write('displayMode: $displayMode, ')
          ..write('positionIndex: $positionIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, shelfId, itemType, bookId, propAssetId, displayMode, positionIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShelfItem &&
          other.id == this.id &&
          other.shelfId == this.shelfId &&
          other.itemType == this.itemType &&
          other.bookId == this.bookId &&
          other.propAssetId == this.propAssetId &&
          other.displayMode == this.displayMode &&
          other.positionIndex == this.positionIndex);
}

class ShelfItemsCompanion extends UpdateCompanion<ShelfItem> {
  final Value<String> id;
  final Value<String> shelfId;
  final Value<String> itemType;
  final Value<String?> bookId;
  final Value<String?> propAssetId;
  final Value<String> displayMode;
  final Value<int> positionIndex;
  final Value<int> rowid;
  const ShelfItemsCompanion({
    this.id = const Value.absent(),
    this.shelfId = const Value.absent(),
    this.itemType = const Value.absent(),
    this.bookId = const Value.absent(),
    this.propAssetId = const Value.absent(),
    this.displayMode = const Value.absent(),
    this.positionIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShelfItemsCompanion.insert({
    required String id,
    required String shelfId,
    required String itemType,
    this.bookId = const Value.absent(),
    this.propAssetId = const Value.absent(),
    this.displayMode = const Value.absent(),
    required int positionIndex,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        shelfId = Value(shelfId),
        itemType = Value(itemType),
        positionIndex = Value(positionIndex);
  static Insertable<ShelfItem> custom({
    Expression<String>? id,
    Expression<String>? shelfId,
    Expression<String>? itemType,
    Expression<String>? bookId,
    Expression<String>? propAssetId,
    Expression<String>? displayMode,
    Expression<int>? positionIndex,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shelfId != null) 'shelf_id': shelfId,
      if (itemType != null) 'item_type': itemType,
      if (bookId != null) 'book_id': bookId,
      if (propAssetId != null) 'prop_asset_id': propAssetId,
      if (displayMode != null) 'display_mode': displayMode,
      if (positionIndex != null) 'position_index': positionIndex,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShelfItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? shelfId,
      Value<String>? itemType,
      Value<String?>? bookId,
      Value<String?>? propAssetId,
      Value<String>? displayMode,
      Value<int>? positionIndex,
      Value<int>? rowid}) {
    return ShelfItemsCompanion(
      id: id ?? this.id,
      shelfId: shelfId ?? this.shelfId,
      itemType: itemType ?? this.itemType,
      bookId: bookId ?? this.bookId,
      propAssetId: propAssetId ?? this.propAssetId,
      displayMode: displayMode ?? this.displayMode,
      positionIndex: positionIndex ?? this.positionIndex,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shelfId.present) {
      map['shelf_id'] = Variable<String>(shelfId.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (propAssetId.present) {
      map['prop_asset_id'] = Variable<String>(propAssetId.value);
    }
    if (displayMode.present) {
      map['display_mode'] = Variable<String>(displayMode.value);
    }
    if (positionIndex.present) {
      map['position_index'] = Variable<int>(positionIndex.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShelfItemsCompanion(')
          ..write('id: $id, ')
          ..write('shelfId: $shelfId, ')
          ..write('itemType: $itemType, ')
          ..write('bookId: $bookId, ')
          ..write('propAssetId: $propAssetId, ')
          ..write('displayMode: $displayMode, ')
          ..write('positionIndex: $positionIndex, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingSessionsTable extends ReadingSessions
    with TableInfo<$ReadingSessionsTable, ReadingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
      'book_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _startTimeMeta =
      const VerificationMeta('startTime');
  @override
  late final GeneratedColumn<int> startTime = GeneratedColumn<int>(
      'start_time', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _durationSecondsMeta =
      const VerificationMeta('durationSeconds');
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
      'duration_seconds', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startPageMeta =
      const VerificationMeta('startPage');
  @override
  late final GeneratedColumn<int> startPage = GeneratedColumn<int>(
      'start_page', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _endPageMeta =
      const VerificationMeta('endPage');
  @override
  late final GeneratedColumn<int> endPage = GeneratedColumn<int>(
      'end_page', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, bookId, startTime, durationSeconds, startPage, endPage];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<ReadingSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(_startTimeMeta,
          startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta));
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
          _durationSecondsMeta,
          durationSeconds.isAcceptableOrUnknown(
              data['duration_seconds']!, _durationSecondsMeta));
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('start_page')) {
      context.handle(_startPageMeta,
          startPage.isAcceptableOrUnknown(data['start_page']!, _startPageMeta));
    } else if (isInserting) {
      context.missing(_startPageMeta);
    }
    if (data.containsKey('end_page')) {
      context.handle(_endPageMeta,
          endPage.isAcceptableOrUnknown(data['end_page']!, _endPageMeta));
    } else if (isInserting) {
      context.missing(_endPageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSession(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}book_id'])!,
      startTime: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start_time'])!,
      durationSeconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_seconds'])!,
      startPage: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start_page'])!,
      endPage: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}end_page'])!,
    );
  }

  @override
  $ReadingSessionsTable createAlias(String alias) {
    return $ReadingSessionsTable(attachedDatabase, alias);
  }
}

class ReadingSession extends DataClass implements Insertable<ReadingSession> {
  final String id;
  final String bookId;
  final int startTime;
  final int durationSeconds;
  final int startPage;
  final int endPage;
  const ReadingSession(
      {required this.id,
      required this.bookId,
      required this.startTime,
      required this.durationSeconds,
      required this.startPage,
      required this.endPage});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['start_time'] = Variable<int>(startTime);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['start_page'] = Variable<int>(startPage);
    map['end_page'] = Variable<int>(endPage);
    return map;
  }

  ReadingSessionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingSessionsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      startTime: Value(startTime),
      durationSeconds: Value(durationSeconds),
      startPage: Value(startPage),
      endPage: Value(endPage),
    );
  }

  factory ReadingSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingSession(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      startTime: serializer.fromJson<int>(json['startTime']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      startPage: serializer.fromJson<int>(json['startPage']),
      endPage: serializer.fromJson<int>(json['endPage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'startTime': serializer.toJson<int>(startTime),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'startPage': serializer.toJson<int>(startPage),
      'endPage': serializer.toJson<int>(endPage),
    };
  }

  ReadingSession copyWith(
          {String? id,
          String? bookId,
          int? startTime,
          int? durationSeconds,
          int? startPage,
          int? endPage}) =>
      ReadingSession(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        startTime: startTime ?? this.startTime,
        durationSeconds: durationSeconds ?? this.durationSeconds,
        startPage: startPage ?? this.startPage,
        endPage: endPage ?? this.endPage,
      );
  ReadingSession copyWithCompanion(ReadingSessionsCompanion data) {
    return ReadingSession(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      startPage: data.startPage.present ? data.startPage.value : this.startPage,
      endPage: data.endPage.present ? data.endPage.value : this.endPage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSession(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('startTime: $startTime, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('startPage: $startPage, ')
          ..write('endPage: $endPage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, bookId, startTime, durationSeconds, startPage, endPage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingSession &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.startTime == this.startTime &&
          other.durationSeconds == this.durationSeconds &&
          other.startPage == this.startPage &&
          other.endPage == this.endPage);
}

class ReadingSessionsCompanion extends UpdateCompanion<ReadingSession> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<int> startTime;
  final Value<int> durationSeconds;
  final Value<int> startPage;
  final Value<int> endPage;
  final Value<int> rowid;
  const ReadingSessionsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.startTime = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.startPage = const Value.absent(),
    this.endPage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingSessionsCompanion.insert({
    required String id,
    required String bookId,
    required int startTime,
    required int durationSeconds,
    required int startPage,
    required int endPage,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bookId = Value(bookId),
        startTime = Value(startTime),
        durationSeconds = Value(durationSeconds),
        startPage = Value(startPage),
        endPage = Value(endPage);
  static Insertable<ReadingSession> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<int>? startTime,
    Expression<int>? durationSeconds,
    Expression<int>? startPage,
    Expression<int>? endPage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (startTime != null) 'start_time': startTime,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (startPage != null) 'start_page': startPage,
      if (endPage != null) 'end_page': endPage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingSessionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? bookId,
      Value<int>? startTime,
      Value<int>? durationSeconds,
      Value<int>? startPage,
      Value<int>? endPage,
      Value<int>? rowid}) {
    return ReadingSessionsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      startTime: startTime ?? this.startTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      startPage: startPage ?? this.startPage,
      endPage: endPage ?? this.endPage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<int>(startTime.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (startPage.present) {
      map['start_page'] = Variable<int>(startPage.value);
    }
    if (endPage.present) {
      map['end_page'] = Variable<int>(endPage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('startTime: $startTime, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('startPage: $startPage, ')
          ..write('endPage: $endPage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookNotesTable extends BookNotes
    with TableInfo<$BookNotesTable, BookNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
      'book_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _noteTypeMeta =
      const VerificationMeta('noteType');
  @override
  late final GeneratedColumn<String> noteType = GeneratedColumn<String>(
      'note_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _paragraphIndexMeta =
      const VerificationMeta('paragraphIndex');
  @override
  late final GeneratedColumn<int> paragraphIndex = GeneratedColumn<int>(
      'paragraph_index', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _highlightColorMeta =
      const VerificationMeta('highlightColor');
  @override
  late final GeneratedColumn<String> highlightColor = GeneratedColumn<String>(
      'highlight_color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _annotationMeta =
      const VerificationMeta('annotation');
  @override
  late final GeneratedColumn<String> annotation = GeneratedColumn<String>(
      'annotation', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        bookId,
        noteType,
        content,
        pageNumber,
        paragraphIndex,
        highlightColor,
        annotation,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_notes';
  @override
  VerificationContext validateIntegrity(Insertable<BookNote> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('note_type')) {
      context.handle(_noteTypeMeta,
          noteType.isAcceptableOrUnknown(data['note_type']!, _noteTypeMeta));
    } else if (isInserting) {
      context.missing(_noteTypeMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    }
    if (data.containsKey('paragraph_index')) {
      context.handle(
          _paragraphIndexMeta,
          paragraphIndex.isAcceptableOrUnknown(
              data['paragraph_index']!, _paragraphIndexMeta));
    }
    if (data.containsKey('highlight_color')) {
      context.handle(
          _highlightColorMeta,
          highlightColor.isAcceptableOrUnknown(
              data['highlight_color']!, _highlightColorMeta));
    }
    if (data.containsKey('annotation')) {
      context.handle(
          _annotationMeta,
          annotation.isAcceptableOrUnknown(
              data['annotation']!, _annotationMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookNote(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}book_id'])!,
      noteType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note_type'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number']),
      paragraphIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paragraph_index']),
      highlightColor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}highlight_color']),
      annotation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}annotation']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BookNotesTable createAlias(String alias) {
    return $BookNotesTable(attachedDatabase, alias);
  }
}

class BookNote extends DataClass implements Insertable<BookNote> {
  final String id;
  final String bookId;
  final String noteType;
  final String content;
  final int? pageNumber;
  final int? paragraphIndex;
  final String? highlightColor;
  final String? annotation;
  final int createdAt;
  const BookNote(
      {required this.id,
      required this.bookId,
      required this.noteType,
      required this.content,
      this.pageNumber,
      this.paragraphIndex,
      this.highlightColor,
      this.annotation,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['note_type'] = Variable<String>(noteType);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || pageNumber != null) {
      map['page_number'] = Variable<int>(pageNumber);
    }
    if (!nullToAbsent || paragraphIndex != null) {
      map['paragraph_index'] = Variable<int>(paragraphIndex);
    }
    if (!nullToAbsent || highlightColor != null) {
      map['highlight_color'] = Variable<String>(highlightColor);
    }
    if (!nullToAbsent || annotation != null) {
      map['annotation'] = Variable<String>(annotation);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  BookNotesCompanion toCompanion(bool nullToAbsent) {
    return BookNotesCompanion(
      id: Value(id),
      bookId: Value(bookId),
      noteType: Value(noteType),
      content: Value(content),
      pageNumber: pageNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(pageNumber),
      paragraphIndex: paragraphIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(paragraphIndex),
      highlightColor: highlightColor == null && nullToAbsent
          ? const Value.absent()
          : Value(highlightColor),
      annotation: annotation == null && nullToAbsent
          ? const Value.absent()
          : Value(annotation),
      createdAt: Value(createdAt),
    );
  }

  factory BookNote.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookNote(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      noteType: serializer.fromJson<String>(json['noteType']),
      content: serializer.fromJson<String>(json['content']),
      pageNumber: serializer.fromJson<int?>(json['pageNumber']),
      paragraphIndex: serializer.fromJson<int?>(json['paragraphIndex']),
      highlightColor: serializer.fromJson<String?>(json['highlightColor']),
      annotation: serializer.fromJson<String?>(json['annotation']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'noteType': serializer.toJson<String>(noteType),
      'content': serializer.toJson<String>(content),
      'pageNumber': serializer.toJson<int?>(pageNumber),
      'paragraphIndex': serializer.toJson<int?>(paragraphIndex),
      'highlightColor': serializer.toJson<String?>(highlightColor),
      'annotation': serializer.toJson<String?>(annotation),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  BookNote copyWith(
          {String? id,
          String? bookId,
          String? noteType,
          String? content,
          Value<int?> pageNumber = const Value.absent(),
          Value<int?> paragraphIndex = const Value.absent(),
          Value<String?> highlightColor = const Value.absent(),
          Value<String?> annotation = const Value.absent(),
          int? createdAt}) =>
      BookNote(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        noteType: noteType ?? this.noteType,
        content: content ?? this.content,
        pageNumber: pageNumber.present ? pageNumber.value : this.pageNumber,
        paragraphIndex:
            paragraphIndex.present ? paragraphIndex.value : this.paragraphIndex,
        highlightColor:
            highlightColor.present ? highlightColor.value : this.highlightColor,
        annotation: annotation.present ? annotation.value : this.annotation,
        createdAt: createdAt ?? this.createdAt,
      );
  BookNote copyWithCompanion(BookNotesCompanion data) {
    return BookNote(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      noteType: data.noteType.present ? data.noteType.value : this.noteType,
      content: data.content.present ? data.content.value : this.content,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      paragraphIndex: data.paragraphIndex.present
          ? data.paragraphIndex.value
          : this.paragraphIndex,
      highlightColor: data.highlightColor.present
          ? data.highlightColor.value
          : this.highlightColor,
      annotation:
          data.annotation.present ? data.annotation.value : this.annotation,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookNote(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('noteType: $noteType, ')
          ..write('content: $content, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('paragraphIndex: $paragraphIndex, ')
          ..write('highlightColor: $highlightColor, ')
          ..write('annotation: $annotation, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bookId, noteType, content, pageNumber,
      paragraphIndex, highlightColor, annotation, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookNote &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.noteType == this.noteType &&
          other.content == this.content &&
          other.pageNumber == this.pageNumber &&
          other.paragraphIndex == this.paragraphIndex &&
          other.highlightColor == this.highlightColor &&
          other.annotation == this.annotation &&
          other.createdAt == this.createdAt);
}

class BookNotesCompanion extends UpdateCompanion<BookNote> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String> noteType;
  final Value<String> content;
  final Value<int?> pageNumber;
  final Value<int?> paragraphIndex;
  final Value<String?> highlightColor;
  final Value<String?> annotation;
  final Value<int> createdAt;
  final Value<int> rowid;
  const BookNotesCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.noteType = const Value.absent(),
    this.content = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.paragraphIndex = const Value.absent(),
    this.highlightColor = const Value.absent(),
    this.annotation = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookNotesCompanion.insert({
    required String id,
    required String bookId,
    required String noteType,
    required String content,
    this.pageNumber = const Value.absent(),
    this.paragraphIndex = const Value.absent(),
    this.highlightColor = const Value.absent(),
    this.annotation = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bookId = Value(bookId),
        noteType = Value(noteType),
        content = Value(content),
        createdAt = Value(createdAt);
  static Insertable<BookNote> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? noteType,
    Expression<String>? content,
    Expression<int>? pageNumber,
    Expression<int>? paragraphIndex,
    Expression<String>? highlightColor,
    Expression<String>? annotation,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (noteType != null) 'note_type': noteType,
      if (content != null) 'content': content,
      if (pageNumber != null) 'page_number': pageNumber,
      if (paragraphIndex != null) 'paragraph_index': paragraphIndex,
      if (highlightColor != null) 'highlight_color': highlightColor,
      if (annotation != null) 'annotation': annotation,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookNotesCompanion copyWith(
      {Value<String>? id,
      Value<String>? bookId,
      Value<String>? noteType,
      Value<String>? content,
      Value<int?>? pageNumber,
      Value<int?>? paragraphIndex,
      Value<String?>? highlightColor,
      Value<String?>? annotation,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return BookNotesCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      noteType: noteType ?? this.noteType,
      content: content ?? this.content,
      pageNumber: pageNumber ?? this.pageNumber,
      paragraphIndex: paragraphIndex ?? this.paragraphIndex,
      highlightColor: highlightColor ?? this.highlightColor,
      annotation: annotation ?? this.annotation,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (noteType.present) {
      map['note_type'] = Variable<String>(noteType.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (paragraphIndex.present) {
      map['paragraph_index'] = Variable<int>(paragraphIndex.value);
    }
    if (highlightColor.present) {
      map['highlight_color'] = Variable<String>(highlightColor.value);
    }
    if (annotation.present) {
      map['annotation'] = Variable<String>(annotation.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookNotesCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('noteType: $noteType, ')
          ..write('content: $content, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('paragraphIndex: $paragraphIndex, ')
          ..write('highlightColor: $highlightColor, ')
          ..write('annotation: $annotation, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookShelvesTable extends BookShelves
    with TableInfo<$BookShelvesTable, BookShelf> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookShelvesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
      'book_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _shelfIdMeta =
      const VerificationMeta('shelfId');
  @override
  late final GeneratedColumn<String> shelfId = GeneratedColumn<String>(
      'shelf_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES shelves (id) ON DELETE CASCADE'));
  @override
  List<GeneratedColumn> get $columns => [bookId, shelfId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_shelves';
  @override
  VerificationContext validateIntegrity(Insertable<BookShelf> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('shelf_id')) {
      context.handle(_shelfIdMeta,
          shelfId.isAcceptableOrUnknown(data['shelf_id']!, _shelfIdMeta));
    } else if (isInserting) {
      context.missing(_shelfIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, shelfId};
  @override
  BookShelf map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookShelf(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}book_id'])!,
      shelfId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}shelf_id'])!,
    );
  }

  @override
  $BookShelvesTable createAlias(String alias) {
    return $BookShelvesTable(attachedDatabase, alias);
  }
}

class BookShelf extends DataClass implements Insertable<BookShelf> {
  final String bookId;
  final String shelfId;
  const BookShelf({required this.bookId, required this.shelfId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['shelf_id'] = Variable<String>(shelfId);
    return map;
  }

  BookShelvesCompanion toCompanion(bool nullToAbsent) {
    return BookShelvesCompanion(
      bookId: Value(bookId),
      shelfId: Value(shelfId),
    );
  }

  factory BookShelf.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookShelf(
      bookId: serializer.fromJson<String>(json['bookId']),
      shelfId: serializer.fromJson<String>(json['shelfId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<String>(bookId),
      'shelfId': serializer.toJson<String>(shelfId),
    };
  }

  BookShelf copyWith({String? bookId, String? shelfId}) => BookShelf(
        bookId: bookId ?? this.bookId,
        shelfId: shelfId ?? this.shelfId,
      );
  BookShelf copyWithCompanion(BookShelvesCompanion data) {
    return BookShelf(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      shelfId: data.shelfId.present ? data.shelfId.value : this.shelfId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookShelf(')
          ..write('bookId: $bookId, ')
          ..write('shelfId: $shelfId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, shelfId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookShelf &&
          other.bookId == this.bookId &&
          other.shelfId == this.shelfId);
}

class BookShelvesCompanion extends UpdateCompanion<BookShelf> {
  final Value<String> bookId;
  final Value<String> shelfId;
  final Value<int> rowid;
  const BookShelvesCompanion({
    this.bookId = const Value.absent(),
    this.shelfId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookShelvesCompanion.insert({
    required String bookId,
    required String shelfId,
    this.rowid = const Value.absent(),
  })  : bookId = Value(bookId),
        shelfId = Value(shelfId);
  static Insertable<BookShelf> custom({
    Expression<String>? bookId,
    Expression<String>? shelfId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (shelfId != null) 'shelf_id': shelfId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookShelvesCompanion copyWith(
      {Value<String>? bookId, Value<String>? shelfId, Value<int>? rowid}) {
    return BookShelvesCompanion(
      bookId: bookId ?? this.bookId,
      shelfId: shelfId ?? this.shelfId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (shelfId.present) {
      map['shelf_id'] = Variable<String>(shelfId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookShelvesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('shelfId: $shelfId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadCyclesTable extends ReadCycles
    with TableInfo<$ReadCyclesTable, ReadCycle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadCyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
      'book_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _cycleNumberMeta =
      const VerificationMeta('cycleNumber');
  @override
  late final GeneratedColumn<int> cycleNumber = GeneratedColumn<int>(
      'cycle_number', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
      'started_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _finishedAtMeta =
      const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<int> finishedAt = GeneratedColumn<int>(
      'finished_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
      'rating', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        bookId,
        cycleNumber,
        startedAt,
        finishedAt,
        rating,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'read_cycles';
  @override
  VerificationContext validateIntegrity(Insertable<ReadCycle> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('cycle_number')) {
      context.handle(
          _cycleNumberMeta,
          cycleNumber.isAcceptableOrUnknown(
              data['cycle_number']!, _cycleNumberMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('finished_at')) {
      context.handle(
          _finishedAtMeta,
          finishedAt.isAcceptableOrUnknown(
              data['finished_at']!, _finishedAtMeta));
    }
    if (data.containsKey('rating')) {
      context.handle(_ratingMeta,
          rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadCycle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadCycle(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}book_id'])!,
      cycleNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cycle_number'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}started_at']),
      finishedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}finished_at']),
      rating: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rating']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ReadCyclesTable createAlias(String alias) {
    return $ReadCyclesTable(attachedDatabase, alias);
  }
}

class ReadCycle extends DataClass implements Insertable<ReadCycle> {
  final String id;
  final String bookId;
  final int cycleNumber;
  final int? startedAt;
  final int? finishedAt;
  final double? rating;
  final String? notes;
  final int createdAt;
  const ReadCycle(
      {required this.id,
      required this.bookId,
      required this.cycleNumber,
      this.startedAt,
      this.finishedAt,
      this.rating,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['cycle_number'] = Variable<int>(cycleNumber);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<int>(startedAt);
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(finishedAt);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<double>(rating);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ReadCyclesCompanion toCompanion(bool nullToAbsent) {
    return ReadCyclesCompanion(
      id: Value(id),
      bookId: Value(bookId),
      cycleNumber: Value(cycleNumber),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      rating:
          rating == null && nullToAbsent ? const Value.absent() : Value(rating),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory ReadCycle.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadCycle(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      cycleNumber: serializer.fromJson<int>(json['cycleNumber']),
      startedAt: serializer.fromJson<int?>(json['startedAt']),
      finishedAt: serializer.fromJson<int?>(json['finishedAt']),
      rating: serializer.fromJson<double?>(json['rating']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'cycleNumber': serializer.toJson<int>(cycleNumber),
      'startedAt': serializer.toJson<int?>(startedAt),
      'finishedAt': serializer.toJson<int?>(finishedAt),
      'rating': serializer.toJson<double?>(rating),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ReadCycle copyWith(
          {String? id,
          String? bookId,
          int? cycleNumber,
          Value<int?> startedAt = const Value.absent(),
          Value<int?> finishedAt = const Value.absent(),
          Value<double?> rating = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          int? createdAt}) =>
      ReadCycle(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        cycleNumber: cycleNumber ?? this.cycleNumber,
        startedAt: startedAt.present ? startedAt.value : this.startedAt,
        finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
        rating: rating.present ? rating.value : this.rating,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  ReadCycle copyWithCompanion(ReadCyclesCompanion data) {
    return ReadCycle(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      cycleNumber:
          data.cycleNumber.present ? data.cycleNumber.value : this.cycleNumber,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt:
          data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
      rating: data.rating.present ? data.rating.value : this.rating,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadCycle(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('cycleNumber: $cycleNumber, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rating: $rating, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, bookId, cycleNumber, startedAt, finishedAt, rating, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadCycle &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.cycleNumber == this.cycleNumber &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.rating == this.rating &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class ReadCyclesCompanion extends UpdateCompanion<ReadCycle> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<int> cycleNumber;
  final Value<int?> startedAt;
  final Value<int?> finishedAt;
  final Value<double?> rating;
  final Value<String?> notes;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ReadCyclesCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.cycleNumber = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadCyclesCompanion.insert({
    required String id,
    required String bookId,
    this.cycleNumber = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.notes = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        bookId = Value(bookId),
        createdAt = Value(createdAt);
  static Insertable<ReadCycle> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<int>? cycleNumber,
    Expression<int>? startedAt,
    Expression<int>? finishedAt,
    Expression<double>? rating,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (cycleNumber != null) 'cycle_number': cycleNumber,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rating != null) 'rating': rating,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadCyclesCompanion copyWith(
      {Value<String>? id,
      Value<String>? bookId,
      Value<int>? cycleNumber,
      Value<int?>? startedAt,
      Value<int?>? finishedAt,
      Value<double?>? rating,
      Value<String?>? notes,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return ReadCyclesCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      cycleNumber: cycleNumber ?? this.cycleNumber,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (cycleNumber.present) {
      map['cycle_number'] = Variable<int>(cycleNumber.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(finishedAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadCyclesCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('cycleNumber: $cycleNumber, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rating: $rating, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingChallengesTable extends ReadingChallenges
    with TableInfo<$ReadingChallengesTable, ReadingChallenge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingChallengesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _metricTypeMeta =
      const VerificationMeta('metricType');
  @override
  late final GeneratedColumn<String> metricType = GeneratedColumn<String>(
      'metric_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('books'));
  static const VerificationMeta _targetValueMeta =
      const VerificationMeta('targetValue');
  @override
  late final GeneratedColumn<int> targetValue = GeneratedColumn<int>(
      'target_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startDateMsMeta =
      const VerificationMeta('startDateMs');
  @override
  late final GeneratedColumn<int> startDateMs = GeneratedColumn<int>(
      'start_date_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _endDateMsMeta =
      const VerificationMeta('endDateMs');
  @override
  late final GeneratedColumn<int> endDateMs = GeneratedColumn<int>(
      'end_date_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _filterFormatMeta =
      const VerificationMeta('filterFormat');
  @override
  late final GeneratedColumn<String> filterFormat = GeneratedColumn<String>(
      'filter_format', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _filterShelfIdMeta =
      const VerificationMeta('filterShelfId');
  @override
  late final GeneratedColumn<String> filterShelfId = GeneratedColumn<String>(
      'filter_shelf_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        description,
        metricType,
        targetValue,
        startDateMs,
        endDateMs,
        filterFormat,
        filterShelfId,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_challenges';
  @override
  VerificationContext validateIntegrity(Insertable<ReadingChallenge> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('metric_type')) {
      context.handle(
          _metricTypeMeta,
          metricType.isAcceptableOrUnknown(
              data['metric_type']!, _metricTypeMeta));
    }
    if (data.containsKey('target_value')) {
      context.handle(
          _targetValueMeta,
          targetValue.isAcceptableOrUnknown(
              data['target_value']!, _targetValueMeta));
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('start_date_ms')) {
      context.handle(
          _startDateMsMeta,
          startDateMs.isAcceptableOrUnknown(
              data['start_date_ms']!, _startDateMsMeta));
    } else if (isInserting) {
      context.missing(_startDateMsMeta);
    }
    if (data.containsKey('end_date_ms')) {
      context.handle(
          _endDateMsMeta,
          endDateMs.isAcceptableOrUnknown(
              data['end_date_ms']!, _endDateMsMeta));
    } else if (isInserting) {
      context.missing(_endDateMsMeta);
    }
    if (data.containsKey('filter_format')) {
      context.handle(
          _filterFormatMeta,
          filterFormat.isAcceptableOrUnknown(
              data['filter_format']!, _filterFormatMeta));
    }
    if (data.containsKey('filter_shelf_id')) {
      context.handle(
          _filterShelfIdMeta,
          filterShelfId.isAcceptableOrUnknown(
              data['filter_shelf_id']!, _filterShelfIdMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingChallenge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingChallenge(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      metricType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metric_type'])!,
      targetValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target_value'])!,
      startDateMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start_date_ms'])!,
      endDateMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}end_date_ms'])!,
      filterFormat: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}filter_format']),
      filterShelfId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}filter_shelf_id']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $ReadingChallengesTable createAlias(String alias) {
    return $ReadingChallengesTable(attachedDatabase, alias);
  }
}

class ReadingChallenge extends DataClass
    implements Insertable<ReadingChallenge> {
  final String id;
  final String title;
  final String? description;

  /// 'books', 'pages', or 'minutes'
  final String metricType;
  final int targetValue;
  final int startDateMs;
  final int endDateMs;
  final String? filterFormat;
  final String? filterShelfId;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const ReadingChallenge(
      {required this.id,
      required this.title,
      this.description,
      required this.metricType,
      required this.targetValue,
      required this.startDateMs,
      required this.endDateMs,
      this.filterFormat,
      this.filterShelfId,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['metric_type'] = Variable<String>(metricType);
    map['target_value'] = Variable<int>(targetValue);
    map['start_date_ms'] = Variable<int>(startDateMs);
    map['end_date_ms'] = Variable<int>(endDateMs);
    if (!nullToAbsent || filterFormat != null) {
      map['filter_format'] = Variable<String>(filterFormat);
    }
    if (!nullToAbsent || filterShelfId != null) {
      map['filter_shelf_id'] = Variable<String>(filterShelfId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  ReadingChallengesCompanion toCompanion(bool nullToAbsent) {
    return ReadingChallengesCompanion(
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      metricType: Value(metricType),
      targetValue: Value(targetValue),
      startDateMs: Value(startDateMs),
      endDateMs: Value(endDateMs),
      filterFormat: filterFormat == null && nullToAbsent
          ? const Value.absent()
          : Value(filterFormat),
      filterShelfId: filterShelfId == null && nullToAbsent
          ? const Value.absent()
          : Value(filterShelfId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ReadingChallenge.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingChallenge(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      metricType: serializer.fromJson<String>(json['metricType']),
      targetValue: serializer.fromJson<int>(json['targetValue']),
      startDateMs: serializer.fromJson<int>(json['startDateMs']),
      endDateMs: serializer.fromJson<int>(json['endDateMs']),
      filterFormat: serializer.fromJson<String?>(json['filterFormat']),
      filterShelfId: serializer.fromJson<String?>(json['filterShelfId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'metricType': serializer.toJson<String>(metricType),
      'targetValue': serializer.toJson<int>(targetValue),
      'startDateMs': serializer.toJson<int>(startDateMs),
      'endDateMs': serializer.toJson<int>(endDateMs),
      'filterFormat': serializer.toJson<String?>(filterFormat),
      'filterShelfId': serializer.toJson<String?>(filterShelfId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  ReadingChallenge copyWith(
          {String? id,
          String? title,
          Value<String?> description = const Value.absent(),
          String? metricType,
          int? targetValue,
          int? startDateMs,
          int? endDateMs,
          Value<String?> filterFormat = const Value.absent(),
          Value<String?> filterShelfId = const Value.absent(),
          int? createdAt,
          int? updatedAt,
          Value<int?> deletedAt = const Value.absent()}) =>
      ReadingChallenge(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description.present ? description.value : this.description,
        metricType: metricType ?? this.metricType,
        targetValue: targetValue ?? this.targetValue,
        startDateMs: startDateMs ?? this.startDateMs,
        endDateMs: endDateMs ?? this.endDateMs,
        filterFormat:
            filterFormat.present ? filterFormat.value : this.filterFormat,
        filterShelfId:
            filterShelfId.present ? filterShelfId.value : this.filterShelfId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  ReadingChallenge copyWithCompanion(ReadingChallengesCompanion data) {
    return ReadingChallenge(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      metricType:
          data.metricType.present ? data.metricType.value : this.metricType,
      targetValue:
          data.targetValue.present ? data.targetValue.value : this.targetValue,
      startDateMs:
          data.startDateMs.present ? data.startDateMs.value : this.startDateMs,
      endDateMs: data.endDateMs.present ? data.endDateMs.value : this.endDateMs,
      filterFormat: data.filterFormat.present
          ? data.filterFormat.value
          : this.filterFormat,
      filterShelfId: data.filterShelfId.present
          ? data.filterShelfId.value
          : this.filterShelfId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingChallenge(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('metricType: $metricType, ')
          ..write('targetValue: $targetValue, ')
          ..write('startDateMs: $startDateMs, ')
          ..write('endDateMs: $endDateMs, ')
          ..write('filterFormat: $filterFormat, ')
          ..write('filterShelfId: $filterShelfId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      description,
      metricType,
      targetValue,
      startDateMs,
      endDateMs,
      filterFormat,
      filterShelfId,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingChallenge &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.metricType == this.metricType &&
          other.targetValue == this.targetValue &&
          other.startDateMs == this.startDateMs &&
          other.endDateMs == this.endDateMs &&
          other.filterFormat == this.filterFormat &&
          other.filterShelfId == this.filterShelfId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ReadingChallengesCompanion extends UpdateCompanion<ReadingChallenge> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> metricType;
  final Value<int> targetValue;
  final Value<int> startDateMs;
  final Value<int> endDateMs;
  final Value<String?> filterFormat;
  final Value<String?> filterShelfId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const ReadingChallengesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.metricType = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.startDateMs = const Value.absent(),
    this.endDateMs = const Value.absent(),
    this.filterFormat = const Value.absent(),
    this.filterShelfId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingChallengesCompanion.insert({
    required String id,
    required String title,
    this.description = const Value.absent(),
    this.metricType = const Value.absent(),
    required int targetValue,
    required int startDateMs,
    required int endDateMs,
    this.filterFormat = const Value.absent(),
    this.filterShelfId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        targetValue = Value(targetValue),
        startDateMs = Value(startDateMs),
        endDateMs = Value(endDateMs),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<ReadingChallenge> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? metricType,
    Expression<int>? targetValue,
    Expression<int>? startDateMs,
    Expression<int>? endDateMs,
    Expression<String>? filterFormat,
    Expression<String>? filterShelfId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (metricType != null) 'metric_type': metricType,
      if (targetValue != null) 'target_value': targetValue,
      if (startDateMs != null) 'start_date_ms': startDateMs,
      if (endDateMs != null) 'end_date_ms': endDateMs,
      if (filterFormat != null) 'filter_format': filterFormat,
      if (filterShelfId != null) 'filter_shelf_id': filterShelfId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingChallengesCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String?>? description,
      Value<String>? metricType,
      Value<int>? targetValue,
      Value<int>? startDateMs,
      Value<int>? endDateMs,
      Value<String?>? filterFormat,
      Value<String?>? filterShelfId,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int?>? deletedAt,
      Value<int>? rowid}) {
    return ReadingChallengesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      metricType: metricType ?? this.metricType,
      targetValue: targetValue ?? this.targetValue,
      startDateMs: startDateMs ?? this.startDateMs,
      endDateMs: endDateMs ?? this.endDateMs,
      filterFormat: filterFormat ?? this.filterFormat,
      filterShelfId: filterShelfId ?? this.filterShelfId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (metricType.present) {
      map['metric_type'] = Variable<String>(metricType.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<int>(targetValue.value);
    }
    if (startDateMs.present) {
      map['start_date_ms'] = Variable<int>(startDateMs.value);
    }
    if (endDateMs.present) {
      map['end_date_ms'] = Variable<int>(endDateMs.value);
    }
    if (filterFormat.present) {
      map['filter_format'] = Variable<String>(filterFormat.value);
    }
    if (filterShelfId.present) {
      map['filter_shelf_id'] = Variable<String>(filterShelfId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingChallengesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('metricType: $metricType, ')
          ..write('targetValue: $targetValue, ')
          ..write('startDateMs: $startDateMs, ')
          ..write('endDateMs: $endDateMs, ')
          ..write('filterFormat: $filterFormat, ')
          ..write('filterShelfId: $filterShelfId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTable books = $BooksTable(this);
  late final $ShelvesTable shelves = $ShelvesTable(this);
  late final $ShelfItemsTable shelfItems = $ShelfItemsTable(this);
  late final $ReadingSessionsTable readingSessions =
      $ReadingSessionsTable(this);
  late final $BookNotesTable bookNotes = $BookNotesTable(this);
  late final $BookShelvesTable bookShelves = $BookShelvesTable(this);
  late final $ReadCyclesTable readCycles = $ReadCyclesTable(this);
  late final $ReadingChallengesTable readingChallenges =
      $ReadingChallengesTable(this);
  late final Index booksIsbn13Idx = Index(
      'books_isbn13_idx', 'CREATE INDEX books_isbn13_idx ON books (isbn13)');
  late final Index booksStatusIdx = Index(
      'books_status_idx', 'CREATE INDEX books_status_idx ON books (status)');
  late final Index booksLastReadAtIdx = Index('books_last_read_at_idx',
      'CREATE INDEX books_last_read_at_idx ON books (last_read_at)');
  late final Index shelvesSortOrderIdx = Index('shelves_sort_order_idx',
      'CREATE INDEX shelves_sort_order_idx ON shelves (sort_order)');
  late final Index shelfItemsShelfIdx = Index('shelf_items_shelf_idx',
      'CREATE INDEX shelf_items_shelf_idx ON shelf_items (shelf_id, position_index)');
  late final Index shelfItemsBookIdx = Index('shelf_items_book_idx',
      'CREATE INDEX shelf_items_book_idx ON shelf_items (book_id)');
  late final Index readingSessionsBookIdx = Index('reading_sessions_book_idx',
      'CREATE INDEX reading_sessions_book_idx ON reading_sessions (book_id)');
  late final Index readingSessionsTimeIdx = Index('reading_sessions_time_idx',
      'CREATE INDEX reading_sessions_time_idx ON reading_sessions (start_time)');
  late final Index bookNotesBookIdx = Index('book_notes_book_idx',
      'CREATE INDEX book_notes_book_idx ON book_notes (book_id)');
  late final Index bookShelvesShelfIdx = Index('book_shelves_shelf_idx',
      'CREATE INDEX book_shelves_shelf_idx ON book_shelves (shelf_id)');
  late final Index readCyclesBookIdx = Index('read_cycles_book_idx',
      'CREATE INDEX read_cycles_book_idx ON read_cycles (book_id)');
  late final Index readCyclesFinishedIdx = Index('read_cycles_finished_idx',
      'CREATE INDEX read_cycles_finished_idx ON read_cycles (finished_at)');
  late final Index readingChallengesDatesIdx = Index(
      'reading_challenges_dates_idx',
      'CREATE INDEX reading_challenges_dates_idx ON reading_challenges (start_date_ms, end_date_ms)');
  late final BookDao bookDao = BookDao(this as AppDatabase);
  late final ShelfDao shelfDao = ShelfDao(this as AppDatabase);
  late final SessionDao sessionDao = SessionDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        books,
        shelves,
        shelfItems,
        readingSessions,
        bookNotes,
        bookShelves,
        readCycles,
        readingChallenges,
        booksIsbn13Idx,
        booksStatusIdx,
        booksLastReadAtIdx,
        shelvesSortOrderIdx,
        shelfItemsShelfIdx,
        shelfItemsBookIdx,
        readingSessionsBookIdx,
        readingSessionsTimeIdx,
        bookNotesBookIdx,
        bookShelvesShelfIdx,
        readCyclesBookIdx,
        readCyclesFinishedIdx,
        readingChallengesDatesIdx
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('shelves',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('shelf_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('shelf_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('reading_sessions', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('book_notes', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('book_shelves', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('shelves',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('book_shelves', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('read_cycles', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$BooksTableCreateCompanionBuilder = BooksCompanion Function({
  required String id,
  Value<String?> isbn13,
  required String title,
  Value<String?> subtitle,
  Value<String?> description,
  Value<String?> publisher,
  Value<String?> publishYear,
  required String authors,
  Value<int> pageCount,
  Value<String> format,
  required String status,
  Value<int?> finishedAt,
  Value<String?> seriesName,
  Value<double?> seriesIndex,
  Value<String?> coverPath,
  Value<String?> backCoverPath,
  Value<String?> customSpinePath,
  Value<String?> pdfPath,
  Value<String?> audioPath,
  Value<int> lastReadPage,
  Value<int?> lastReadParagraphIndex,
  Value<int?> totalDurationMinutes,
  Value<int?> listenedDurationMinutes,
  Value<int?> lentAt,
  Value<int?> remindAfterDays,
  required int spineColorHex,
  required int spineTextHex,
  Value<double?> rating,
  Value<double?> ratingPlot,
  Value<double?> ratingCharacters,
  Value<double?> ratingWriting,
  Value<double?> ratingPacing,
  Value<int?> lastReadAt,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$BooksTableUpdateCompanionBuilder = BooksCompanion Function({
  Value<String> id,
  Value<String?> isbn13,
  Value<String> title,
  Value<String?> subtitle,
  Value<String?> description,
  Value<String?> publisher,
  Value<String?> publishYear,
  Value<String> authors,
  Value<int> pageCount,
  Value<String> format,
  Value<String> status,
  Value<int?> finishedAt,
  Value<String?> seriesName,
  Value<double?> seriesIndex,
  Value<String?> coverPath,
  Value<String?> backCoverPath,
  Value<String?> customSpinePath,
  Value<String?> pdfPath,
  Value<String?> audioPath,
  Value<int> lastReadPage,
  Value<int?> lastReadParagraphIndex,
  Value<int?> totalDurationMinutes,
  Value<int?> listenedDurationMinutes,
  Value<int?> lentAt,
  Value<int?> remindAfterDays,
  Value<int> spineColorHex,
  Value<int> spineTextHex,
  Value<double?> rating,
  Value<double?> ratingPlot,
  Value<double?> ratingCharacters,
  Value<double?> ratingWriting,
  Value<double?> ratingPacing,
  Value<int?> lastReadAt,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

final class $$BooksTableReferences
    extends BaseReferences<_$AppDatabase, $BooksTable, Book> {
  $$BooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShelfItemsTable, List<ShelfItem>>
      _shelfItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.shelfItems,
          aliasName: $_aliasNameGenerator(db.books.id, db.shelfItems.bookId));

  $$ShelfItemsTableProcessedTableManager get shelfItemsRefs {
    final manager = $$ShelfItemsTableTableManager($_db, $_db.shelfItems)
        .filter((f) => f.bookId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_shelfItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ReadingSessionsTable, List<ReadingSession>>
      _readingSessionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.readingSessions,
              aliasName:
                  $_aliasNameGenerator(db.books.id, db.readingSessions.bookId));

  $$ReadingSessionsTableProcessedTableManager get readingSessionsRefs {
    final manager =
        $$ReadingSessionsTableTableManager($_db, $_db.readingSessions)
            .filter((f) => f.bookId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_readingSessionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BookNotesTable, List<BookNote>>
      _bookNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.bookNotes,
          aliasName: $_aliasNameGenerator(db.books.id, db.bookNotes.bookId));

  $$BookNotesTableProcessedTableManager get bookNotesRefs {
    final manager = $$BookNotesTableTableManager($_db, $_db.bookNotes)
        .filter((f) => f.bookId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_bookNotesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BookShelvesTable, List<BookShelf>>
      _bookShelvesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.bookShelves,
          aliasName: $_aliasNameGenerator(db.books.id, db.bookShelves.bookId));

  $$BookShelvesTableProcessedTableManager get bookShelvesRefs {
    final manager = $$BookShelvesTableTableManager($_db, $_db.bookShelves)
        .filter((f) => f.bookId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_bookShelvesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ReadCyclesTable, List<ReadCycle>>
      _readCyclesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.readCycles,
          aliasName: $_aliasNameGenerator(db.books.id, db.readCycles.bookId));

  $$ReadCyclesTableProcessedTableManager get readCyclesRefs {
    final manager = $$ReadCyclesTableTableManager($_db, $_db.readCycles)
        .filter((f) => f.bookId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_readCyclesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get isbn13 => $composableBuilder(
      column: $table.isbn13, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subtitle => $composableBuilder(
      column: $table.subtitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get publisher => $composableBuilder(
      column: $table.publisher, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get publishYear => $composableBuilder(
      column: $table.publishYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get authors => $composableBuilder(
      column: $table.authors, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageCount => $composableBuilder(
      column: $table.pageCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get format => $composableBuilder(
      column: $table.format, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get seriesName => $composableBuilder(
      column: $table.seriesName, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get seriesIndex => $composableBuilder(
      column: $table.seriesIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverPath => $composableBuilder(
      column: $table.coverPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backCoverPath => $composableBuilder(
      column: $table.backCoverPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customSpinePath => $composableBuilder(
      column: $table.customSpinePath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pdfPath => $composableBuilder(
      column: $table.pdfPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get audioPath => $composableBuilder(
      column: $table.audioPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastReadPage => $composableBuilder(
      column: $table.lastReadPage, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastReadParagraphIndex => $composableBuilder(
      column: $table.lastReadParagraphIndex,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalDurationMinutes => $composableBuilder(
      column: $table.totalDurationMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get listenedDurationMinutes => $composableBuilder(
      column: $table.listenedDurationMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lentAt => $composableBuilder(
      column: $table.lentAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get remindAfterDays => $composableBuilder(
      column: $table.remindAfterDays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get spineColorHex => $composableBuilder(
      column: $table.spineColorHex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get spineTextHex => $composableBuilder(
      column: $table.spineTextHex, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ratingPlot => $composableBuilder(
      column: $table.ratingPlot, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ratingCharacters => $composableBuilder(
      column: $table.ratingCharacters,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ratingWriting => $composableBuilder(
      column: $table.ratingWriting, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ratingPacing => $composableBuilder(
      column: $table.ratingPacing, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> shelfItemsRefs(
      Expression<bool> Function($$ShelfItemsTableFilterComposer f) f) {
    final $$ShelfItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shelfItems,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelfItemsTableFilterComposer(
              $db: $db,
              $table: $db.shelfItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> readingSessionsRefs(
      Expression<bool> Function($$ReadingSessionsTableFilterComposer f) f) {
    final $$ReadingSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.readingSessions,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ReadingSessionsTableFilterComposer(
              $db: $db,
              $table: $db.readingSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> bookNotesRefs(
      Expression<bool> Function($$BookNotesTableFilterComposer f) f) {
    final $$BookNotesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookNotes,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookNotesTableFilterComposer(
              $db: $db,
              $table: $db.bookNotes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> bookShelvesRefs(
      Expression<bool> Function($$BookShelvesTableFilterComposer f) f) {
    final $$BookShelvesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookShelves,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookShelvesTableFilterComposer(
              $db: $db,
              $table: $db.bookShelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> readCyclesRefs(
      Expression<bool> Function($$ReadCyclesTableFilterComposer f) f) {
    final $$ReadCyclesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.readCycles,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ReadCyclesTableFilterComposer(
              $db: $db,
              $table: $db.readCycles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BooksTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get isbn13 => $composableBuilder(
      column: $table.isbn13, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subtitle => $composableBuilder(
      column: $table.subtitle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get publisher => $composableBuilder(
      column: $table.publisher, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get publishYear => $composableBuilder(
      column: $table.publishYear, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get authors => $composableBuilder(
      column: $table.authors, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageCount => $composableBuilder(
      column: $table.pageCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get format => $composableBuilder(
      column: $table.format, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get seriesName => $composableBuilder(
      column: $table.seriesName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get seriesIndex => $composableBuilder(
      column: $table.seriesIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverPath => $composableBuilder(
      column: $table.coverPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backCoverPath => $composableBuilder(
      column: $table.backCoverPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customSpinePath => $composableBuilder(
      column: $table.customSpinePath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pdfPath => $composableBuilder(
      column: $table.pdfPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get audioPath => $composableBuilder(
      column: $table.audioPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastReadPage => $composableBuilder(
      column: $table.lastReadPage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastReadParagraphIndex => $composableBuilder(
      column: $table.lastReadParagraphIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalDurationMinutes => $composableBuilder(
      column: $table.totalDurationMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get listenedDurationMinutes => $composableBuilder(
      column: $table.listenedDurationMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lentAt => $composableBuilder(
      column: $table.lentAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get remindAfterDays => $composableBuilder(
      column: $table.remindAfterDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get spineColorHex => $composableBuilder(
      column: $table.spineColorHex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get spineTextHex => $composableBuilder(
      column: $table.spineTextHex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ratingPlot => $composableBuilder(
      column: $table.ratingPlot, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ratingCharacters => $composableBuilder(
      column: $table.ratingCharacters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ratingWriting => $composableBuilder(
      column: $table.ratingWriting,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ratingPacing => $composableBuilder(
      column: $table.ratingPacing,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get isbn13 =>
      $composableBuilder(column: $table.isbn13, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get publishYear => $composableBuilder(
      column: $table.publishYear, builder: (column) => column);

  GeneratedColumn<String> get authors =>
      $composableBuilder(column: $table.authors, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => column);

  GeneratedColumn<String> get seriesName => $composableBuilder(
      column: $table.seriesName, builder: (column) => column);

  GeneratedColumn<double> get seriesIndex => $composableBuilder(
      column: $table.seriesIndex, builder: (column) => column);

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<String> get backCoverPath => $composableBuilder(
      column: $table.backCoverPath, builder: (column) => column);

  GeneratedColumn<String> get customSpinePath => $composableBuilder(
      column: $table.customSpinePath, builder: (column) => column);

  GeneratedColumn<String> get pdfPath =>
      $composableBuilder(column: $table.pdfPath, builder: (column) => column);

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<int> get lastReadPage => $composableBuilder(
      column: $table.lastReadPage, builder: (column) => column);

  GeneratedColumn<int> get lastReadParagraphIndex => $composableBuilder(
      column: $table.lastReadParagraphIndex, builder: (column) => column);

  GeneratedColumn<int> get totalDurationMinutes => $composableBuilder(
      column: $table.totalDurationMinutes, builder: (column) => column);

  GeneratedColumn<int> get listenedDurationMinutes => $composableBuilder(
      column: $table.listenedDurationMinutes, builder: (column) => column);

  GeneratedColumn<int> get lentAt =>
      $composableBuilder(column: $table.lentAt, builder: (column) => column);

  GeneratedColumn<int> get remindAfterDays => $composableBuilder(
      column: $table.remindAfterDays, builder: (column) => column);

  GeneratedColumn<int> get spineColorHex => $composableBuilder(
      column: $table.spineColorHex, builder: (column) => column);

  GeneratedColumn<int> get spineTextHex => $composableBuilder(
      column: $table.spineTextHex, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<double> get ratingPlot => $composableBuilder(
      column: $table.ratingPlot, builder: (column) => column);

  GeneratedColumn<double> get ratingCharacters => $composableBuilder(
      column: $table.ratingCharacters, builder: (column) => column);

  GeneratedColumn<double> get ratingWriting => $composableBuilder(
      column: $table.ratingWriting, builder: (column) => column);

  GeneratedColumn<double> get ratingPacing => $composableBuilder(
      column: $table.ratingPacing, builder: (column) => column);

  GeneratedColumn<int> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> shelfItemsRefs<T extends Object>(
      Expression<T> Function($$ShelfItemsTableAnnotationComposer a) f) {
    final $$ShelfItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shelfItems,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelfItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.shelfItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> readingSessionsRefs<T extends Object>(
      Expression<T> Function($$ReadingSessionsTableAnnotationComposer a) f) {
    final $$ReadingSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.readingSessions,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ReadingSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.readingSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> bookNotesRefs<T extends Object>(
      Expression<T> Function($$BookNotesTableAnnotationComposer a) f) {
    final $$BookNotesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookNotes,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookNotesTableAnnotationComposer(
              $db: $db,
              $table: $db.bookNotes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> bookShelvesRefs<T extends Object>(
      Expression<T> Function($$BookShelvesTableAnnotationComposer a) f) {
    final $$BookShelvesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookShelves,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookShelvesTableAnnotationComposer(
              $db: $db,
              $table: $db.bookShelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> readCyclesRefs<T extends Object>(
      Expression<T> Function($$ReadCyclesTableAnnotationComposer a) f) {
    final $$ReadCyclesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.readCycles,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ReadCyclesTableAnnotationComposer(
              $db: $db,
              $table: $db.readCycles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BooksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BooksTable,
    Book,
    $$BooksTableFilterComposer,
    $$BooksTableOrderingComposer,
    $$BooksTableAnnotationComposer,
    $$BooksTableCreateCompanionBuilder,
    $$BooksTableUpdateCompanionBuilder,
    (Book, $$BooksTableReferences),
    Book,
    PrefetchHooks Function(
        {bool shelfItemsRefs,
        bool readingSessionsRefs,
        bool bookNotesRefs,
        bool bookShelvesRefs,
        bool readCyclesRefs})> {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> isbn13 = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> subtitle = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> publisher = const Value.absent(),
            Value<String?> publishYear = const Value.absent(),
            Value<String> authors = const Value.absent(),
            Value<int> pageCount = const Value.absent(),
            Value<String> format = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> finishedAt = const Value.absent(),
            Value<String?> seriesName = const Value.absent(),
            Value<double?> seriesIndex = const Value.absent(),
            Value<String?> coverPath = const Value.absent(),
            Value<String?> backCoverPath = const Value.absent(),
            Value<String?> customSpinePath = const Value.absent(),
            Value<String?> pdfPath = const Value.absent(),
            Value<String?> audioPath = const Value.absent(),
            Value<int> lastReadPage = const Value.absent(),
            Value<int?> lastReadParagraphIndex = const Value.absent(),
            Value<int?> totalDurationMinutes = const Value.absent(),
            Value<int?> listenedDurationMinutes = const Value.absent(),
            Value<int?> lentAt = const Value.absent(),
            Value<int?> remindAfterDays = const Value.absent(),
            Value<int> spineColorHex = const Value.absent(),
            Value<int> spineTextHex = const Value.absent(),
            Value<double?> rating = const Value.absent(),
            Value<double?> ratingPlot = const Value.absent(),
            Value<double?> ratingCharacters = const Value.absent(),
            Value<double?> ratingWriting = const Value.absent(),
            Value<double?> ratingPacing = const Value.absent(),
            Value<int?> lastReadAt = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BooksCompanion(
            id: id,
            isbn13: isbn13,
            title: title,
            subtitle: subtitle,
            description: description,
            publisher: publisher,
            publishYear: publishYear,
            authors: authors,
            pageCount: pageCount,
            format: format,
            status: status,
            finishedAt: finishedAt,
            seriesName: seriesName,
            seriesIndex: seriesIndex,
            coverPath: coverPath,
            backCoverPath: backCoverPath,
            customSpinePath: customSpinePath,
            pdfPath: pdfPath,
            audioPath: audioPath,
            lastReadPage: lastReadPage,
            lastReadParagraphIndex: lastReadParagraphIndex,
            totalDurationMinutes: totalDurationMinutes,
            listenedDurationMinutes: listenedDurationMinutes,
            lentAt: lentAt,
            remindAfterDays: remindAfterDays,
            spineColorHex: spineColorHex,
            spineTextHex: spineTextHex,
            rating: rating,
            ratingPlot: ratingPlot,
            ratingCharacters: ratingCharacters,
            ratingWriting: ratingWriting,
            ratingPacing: ratingPacing,
            lastReadAt: lastReadAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> isbn13 = const Value.absent(),
            required String title,
            Value<String?> subtitle = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> publisher = const Value.absent(),
            Value<String?> publishYear = const Value.absent(),
            required String authors,
            Value<int> pageCount = const Value.absent(),
            Value<String> format = const Value.absent(),
            required String status,
            Value<int?> finishedAt = const Value.absent(),
            Value<String?> seriesName = const Value.absent(),
            Value<double?> seriesIndex = const Value.absent(),
            Value<String?> coverPath = const Value.absent(),
            Value<String?> backCoverPath = const Value.absent(),
            Value<String?> customSpinePath = const Value.absent(),
            Value<String?> pdfPath = const Value.absent(),
            Value<String?> audioPath = const Value.absent(),
            Value<int> lastReadPage = const Value.absent(),
            Value<int?> lastReadParagraphIndex = const Value.absent(),
            Value<int?> totalDurationMinutes = const Value.absent(),
            Value<int?> listenedDurationMinutes = const Value.absent(),
            Value<int?> lentAt = const Value.absent(),
            Value<int?> remindAfterDays = const Value.absent(),
            required int spineColorHex,
            required int spineTextHex,
            Value<double?> rating = const Value.absent(),
            Value<double?> ratingPlot = const Value.absent(),
            Value<double?> ratingCharacters = const Value.absent(),
            Value<double?> ratingWriting = const Value.absent(),
            Value<double?> ratingPacing = const Value.absent(),
            Value<int?> lastReadAt = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BooksCompanion.insert(
            id: id,
            isbn13: isbn13,
            title: title,
            subtitle: subtitle,
            description: description,
            publisher: publisher,
            publishYear: publishYear,
            authors: authors,
            pageCount: pageCount,
            format: format,
            status: status,
            finishedAt: finishedAt,
            seriesName: seriesName,
            seriesIndex: seriesIndex,
            coverPath: coverPath,
            backCoverPath: backCoverPath,
            customSpinePath: customSpinePath,
            pdfPath: pdfPath,
            audioPath: audioPath,
            lastReadPage: lastReadPage,
            lastReadParagraphIndex: lastReadParagraphIndex,
            totalDurationMinutes: totalDurationMinutes,
            listenedDurationMinutes: listenedDurationMinutes,
            lentAt: lentAt,
            remindAfterDays: remindAfterDays,
            spineColorHex: spineColorHex,
            spineTextHex: spineTextHex,
            rating: rating,
            ratingPlot: ratingPlot,
            ratingCharacters: ratingCharacters,
            ratingWriting: ratingWriting,
            ratingPacing: ratingPacing,
            lastReadAt: lastReadAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$BooksTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {shelfItemsRefs = false,
              readingSessionsRefs = false,
              bookNotesRefs = false,
              bookShelvesRefs = false,
              readCyclesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shelfItemsRefs) db.shelfItems,
                if (readingSessionsRefs) db.readingSessions,
                if (bookNotesRefs) db.bookNotes,
                if (bookShelvesRefs) db.bookShelves,
                if (readCyclesRefs) db.readCycles
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shelfItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._shelfItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .shelfItemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (readingSessionsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$BooksTableReferences
                            ._readingSessionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .readingSessionsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (bookNotesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._bookNotesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0).bookNotesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (bookShelvesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._bookShelvesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .bookShelvesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items),
                  if (readCyclesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._readCyclesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .readCyclesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.bookId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$BooksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BooksTable,
    Book,
    $$BooksTableFilterComposer,
    $$BooksTableOrderingComposer,
    $$BooksTableAnnotationComposer,
    $$BooksTableCreateCompanionBuilder,
    $$BooksTableUpdateCompanionBuilder,
    (Book, $$BooksTableReferences),
    Book,
    PrefetchHooks Function(
        {bool shelfItemsRefs,
        bool readingSessionsRefs,
        bool bookNotesRefs,
        bool bookShelvesRefs,
        bool readCyclesRefs})>;
typedef $$ShelvesTableCreateCompanionBuilder = ShelvesCompanion Function({
  required String id,
  required String name,
  Value<String> woodThemeId,
  Value<String> wallThemeId,
  required int sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$ShelvesTableUpdateCompanionBuilder = ShelvesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> woodThemeId,
  Value<String> wallThemeId,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

final class $$ShelvesTableReferences
    extends BaseReferences<_$AppDatabase, $ShelvesTable, Shelf> {
  $$ShelvesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShelfItemsTable, List<ShelfItem>>
      _shelfItemsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.shelfItems,
              aliasName:
                  $_aliasNameGenerator(db.shelves.id, db.shelfItems.shelfId));

  $$ShelfItemsTableProcessedTableManager get shelfItemsRefs {
    final manager = $$ShelfItemsTableTableManager($_db, $_db.shelfItems)
        .filter((f) => f.shelfId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_shelfItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BookShelvesTable, List<BookShelf>>
      _bookShelvesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.bookShelves,
              aliasName:
                  $_aliasNameGenerator(db.shelves.id, db.bookShelves.shelfId));

  $$BookShelvesTableProcessedTableManager get bookShelvesRefs {
    final manager = $$BookShelvesTableTableManager($_db, $_db.bookShelves)
        .filter((f) => f.shelfId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_bookShelvesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ShelvesTableFilterComposer
    extends Composer<_$AppDatabase, $ShelvesTable> {
  $$ShelvesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get woodThemeId => $composableBuilder(
      column: $table.woodThemeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wallThemeId => $composableBuilder(
      column: $table.wallThemeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> shelfItemsRefs(
      Expression<bool> Function($$ShelfItemsTableFilterComposer f) f) {
    final $$ShelfItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shelfItems,
        getReferencedColumn: (t) => t.shelfId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelfItemsTableFilterComposer(
              $db: $db,
              $table: $db.shelfItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> bookShelvesRefs(
      Expression<bool> Function($$BookShelvesTableFilterComposer f) f) {
    final $$BookShelvesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookShelves,
        getReferencedColumn: (t) => t.shelfId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookShelvesTableFilterComposer(
              $db: $db,
              $table: $db.bookShelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ShelvesTableOrderingComposer
    extends Composer<_$AppDatabase, $ShelvesTable> {
  $$ShelvesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get woodThemeId => $composableBuilder(
      column: $table.woodThemeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wallThemeId => $composableBuilder(
      column: $table.wallThemeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$ShelvesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShelvesTable> {
  $$ShelvesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get woodThemeId => $composableBuilder(
      column: $table.woodThemeId, builder: (column) => column);

  GeneratedColumn<String> get wallThemeId => $composableBuilder(
      column: $table.wallThemeId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> shelfItemsRefs<T extends Object>(
      Expression<T> Function($$ShelfItemsTableAnnotationComposer a) f) {
    final $$ShelfItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.shelfItems,
        getReferencedColumn: (t) => t.shelfId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelfItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.shelfItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> bookShelvesRefs<T extends Object>(
      Expression<T> Function($$BookShelvesTableAnnotationComposer a) f) {
    final $$BookShelvesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookShelves,
        getReferencedColumn: (t) => t.shelfId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookShelvesTableAnnotationComposer(
              $db: $db,
              $table: $db.bookShelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ShelvesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ShelvesTable,
    Shelf,
    $$ShelvesTableFilterComposer,
    $$ShelvesTableOrderingComposer,
    $$ShelvesTableAnnotationComposer,
    $$ShelvesTableCreateCompanionBuilder,
    $$ShelvesTableUpdateCompanionBuilder,
    (Shelf, $$ShelvesTableReferences),
    Shelf,
    PrefetchHooks Function({bool shelfItemsRefs, bool bookShelvesRefs})> {
  $$ShelvesTableTableManager(_$AppDatabase db, $ShelvesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShelvesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShelvesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShelvesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> woodThemeId = const Value.absent(),
            Value<String> wallThemeId = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ShelvesCompanion(
            id: id,
            name: name,
            woodThemeId: woodThemeId,
            wallThemeId: wallThemeId,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String> woodThemeId = const Value.absent(),
            Value<String> wallThemeId = const Value.absent(),
            required int sortOrder,
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ShelvesCompanion.insert(
            id: id,
            name: name,
            woodThemeId: woodThemeId,
            wallThemeId: wallThemeId,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ShelvesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {shelfItemsRefs = false, bookShelvesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (shelfItemsRefs) db.shelfItems,
                if (bookShelvesRefs) db.bookShelves
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shelfItemsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShelvesTableReferences._shelfItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShelvesTableReferences(db, table, p0)
                                .shelfItemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shelfId == item.id),
                        typedResults: items),
                  if (bookShelvesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$ShelvesTableReferences._bookShelvesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ShelvesTableReferences(db, table, p0)
                                .bookShelvesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.shelfId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ShelvesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ShelvesTable,
    Shelf,
    $$ShelvesTableFilterComposer,
    $$ShelvesTableOrderingComposer,
    $$ShelvesTableAnnotationComposer,
    $$ShelvesTableCreateCompanionBuilder,
    $$ShelvesTableUpdateCompanionBuilder,
    (Shelf, $$ShelvesTableReferences),
    Shelf,
    PrefetchHooks Function({bool shelfItemsRefs, bool bookShelvesRefs})>;
typedef $$ShelfItemsTableCreateCompanionBuilder = ShelfItemsCompanion Function({
  required String id,
  required String shelfId,
  required String itemType,
  Value<String?> bookId,
  Value<String?> propAssetId,
  Value<String> displayMode,
  required int positionIndex,
  Value<int> rowid,
});
typedef $$ShelfItemsTableUpdateCompanionBuilder = ShelfItemsCompanion Function({
  Value<String> id,
  Value<String> shelfId,
  Value<String> itemType,
  Value<String?> bookId,
  Value<String?> propAssetId,
  Value<String> displayMode,
  Value<int> positionIndex,
  Value<int> rowid,
});

final class $$ShelfItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ShelfItemsTable, ShelfItem> {
  $$ShelfItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShelvesTable _shelfIdTable(_$AppDatabase db) => db.shelves
      .createAlias($_aliasNameGenerator(db.shelfItems.shelfId, db.shelves.id));

  $$ShelvesTableProcessedTableManager get shelfId {
    final manager = $$ShelvesTableTableManager($_db, $_db.shelves)
        .filter((f) => f.id($_item.shelfId));
    final item = $_typedResult.readTableOrNull(_shelfIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books
      .createAlias($_aliasNameGenerator(db.shelfItems.bookId, db.books.id));

  $$BooksTableProcessedTableManager? get bookId {
    if ($_item.bookId == null) return null;
    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id($_item.bookId!));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ShelfItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get propAssetId => $composableBuilder(
      column: $table.propAssetId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayMode => $composableBuilder(
      column: $table.displayMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get positionIndex => $composableBuilder(
      column: $table.positionIndex, builder: (column) => ColumnFilters(column));

  $$ShelvesTableFilterComposer get shelfId {
    final $$ShelvesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shelfId,
        referencedTable: $db.shelves,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelvesTableFilterComposer(
              $db: $db,
              $table: $db.shelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShelfItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get propAssetId => $composableBuilder(
      column: $table.propAssetId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayMode => $composableBuilder(
      column: $table.displayMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get positionIndex => $composableBuilder(
      column: $table.positionIndex,
      builder: (column) => ColumnOrderings(column));

  $$ShelvesTableOrderingComposer get shelfId {
    final $$ShelvesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shelfId,
        referencedTable: $db.shelves,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelvesTableOrderingComposer(
              $db: $db,
              $table: $db.shelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShelfItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShelfItemsTable> {
  $$ShelfItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get propAssetId => $composableBuilder(
      column: $table.propAssetId, builder: (column) => column);

  GeneratedColumn<String> get displayMode => $composableBuilder(
      column: $table.displayMode, builder: (column) => column);

  GeneratedColumn<int> get positionIndex => $composableBuilder(
      column: $table.positionIndex, builder: (column) => column);

  $$ShelvesTableAnnotationComposer get shelfId {
    final $$ShelvesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shelfId,
        referencedTable: $db.shelves,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelvesTableAnnotationComposer(
              $db: $db,
              $table: $db.shelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ShelfItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ShelfItemsTable,
    ShelfItem,
    $$ShelfItemsTableFilterComposer,
    $$ShelfItemsTableOrderingComposer,
    $$ShelfItemsTableAnnotationComposer,
    $$ShelfItemsTableCreateCompanionBuilder,
    $$ShelfItemsTableUpdateCompanionBuilder,
    (ShelfItem, $$ShelfItemsTableReferences),
    ShelfItem,
    PrefetchHooks Function({bool shelfId, bool bookId})> {
  $$ShelfItemsTableTableManager(_$AppDatabase db, $ShelfItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShelfItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShelfItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShelfItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> shelfId = const Value.absent(),
            Value<String> itemType = const Value.absent(),
            Value<String?> bookId = const Value.absent(),
            Value<String?> propAssetId = const Value.absent(),
            Value<String> displayMode = const Value.absent(),
            Value<int> positionIndex = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ShelfItemsCompanion(
            id: id,
            shelfId: shelfId,
            itemType: itemType,
            bookId: bookId,
            propAssetId: propAssetId,
            displayMode: displayMode,
            positionIndex: positionIndex,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String shelfId,
            required String itemType,
            Value<String?> bookId = const Value.absent(),
            Value<String?> propAssetId = const Value.absent(),
            Value<String> displayMode = const Value.absent(),
            required int positionIndex,
            Value<int> rowid = const Value.absent(),
          }) =>
              ShelfItemsCompanion.insert(
            id: id,
            shelfId: shelfId,
            itemType: itemType,
            bookId: bookId,
            propAssetId: propAssetId,
            displayMode: displayMode,
            positionIndex: positionIndex,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ShelfItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({shelfId = false, bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (shelfId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shelfId,
                    referencedTable:
                        $$ShelfItemsTableReferences._shelfIdTable(db),
                    referencedColumn:
                        $$ShelfItemsTableReferences._shelfIdTable(db).id,
                  ) as T;
                }
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $$ShelfItemsTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$ShelfItemsTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ShelfItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ShelfItemsTable,
    ShelfItem,
    $$ShelfItemsTableFilterComposer,
    $$ShelfItemsTableOrderingComposer,
    $$ShelfItemsTableAnnotationComposer,
    $$ShelfItemsTableCreateCompanionBuilder,
    $$ShelfItemsTableUpdateCompanionBuilder,
    (ShelfItem, $$ShelfItemsTableReferences),
    ShelfItem,
    PrefetchHooks Function({bool shelfId, bool bookId})>;
typedef $$ReadingSessionsTableCreateCompanionBuilder = ReadingSessionsCompanion
    Function({
  required String id,
  required String bookId,
  required int startTime,
  required int durationSeconds,
  required int startPage,
  required int endPage,
  Value<int> rowid,
});
typedef $$ReadingSessionsTableUpdateCompanionBuilder = ReadingSessionsCompanion
    Function({
  Value<String> id,
  Value<String> bookId,
  Value<int> startTime,
  Value<int> durationSeconds,
  Value<int> startPage,
  Value<int> endPage,
  Value<int> rowid,
});

final class $$ReadingSessionsTableReferences extends BaseReferences<
    _$AppDatabase, $ReadingSessionsTable, ReadingSession> {
  $$ReadingSessionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books.createAlias(
      $_aliasNameGenerator(db.readingSessions.bookId, db.books.id));

  $$BooksTableProcessedTableManager get bookId {
    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id($_item.bookId));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ReadingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startPage => $composableBuilder(
      column: $table.startPage, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endPage => $composableBuilder(
      column: $table.endPage, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startTime => $composableBuilder(
      column: $table.startTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startPage => $composableBuilder(
      column: $table.startPage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endPage => $composableBuilder(
      column: $table.endPage, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds, builder: (column) => column);

  GeneratedColumn<int> get startPage =>
      $composableBuilder(column: $table.startPage, builder: (column) => column);

  GeneratedColumn<int> get endPage =>
      $composableBuilder(column: $table.endPage, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadingSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReadingSessionsTable,
    ReadingSession,
    $$ReadingSessionsTableFilterComposer,
    $$ReadingSessionsTableOrderingComposer,
    $$ReadingSessionsTableAnnotationComposer,
    $$ReadingSessionsTableCreateCompanionBuilder,
    $$ReadingSessionsTableUpdateCompanionBuilder,
    (ReadingSession, $$ReadingSessionsTableReferences),
    ReadingSession,
    PrefetchHooks Function({bool bookId})> {
  $$ReadingSessionsTableTableManager(
      _$AppDatabase db, $ReadingSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> bookId = const Value.absent(),
            Value<int> startTime = const Value.absent(),
            Value<int> durationSeconds = const Value.absent(),
            Value<int> startPage = const Value.absent(),
            Value<int> endPage = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadingSessionsCompanion(
            id: id,
            bookId: bookId,
            startTime: startTime,
            durationSeconds: durationSeconds,
            startPage: startPage,
            endPage: endPage,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String bookId,
            required int startTime,
            required int durationSeconds,
            required int startPage,
            required int endPage,
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadingSessionsCompanion.insert(
            id: id,
            bookId: bookId,
            startTime: startTime,
            durationSeconds: durationSeconds,
            startPage: startPage,
            endPage: endPage,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ReadingSessionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $$ReadingSessionsTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$ReadingSessionsTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ReadingSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReadingSessionsTable,
    ReadingSession,
    $$ReadingSessionsTableFilterComposer,
    $$ReadingSessionsTableOrderingComposer,
    $$ReadingSessionsTableAnnotationComposer,
    $$ReadingSessionsTableCreateCompanionBuilder,
    $$ReadingSessionsTableUpdateCompanionBuilder,
    (ReadingSession, $$ReadingSessionsTableReferences),
    ReadingSession,
    PrefetchHooks Function({bool bookId})>;
typedef $$BookNotesTableCreateCompanionBuilder = BookNotesCompanion Function({
  required String id,
  required String bookId,
  required String noteType,
  required String content,
  Value<int?> pageNumber,
  Value<int?> paragraphIndex,
  Value<String?> highlightColor,
  Value<String?> annotation,
  required int createdAt,
  Value<int> rowid,
});
typedef $$BookNotesTableUpdateCompanionBuilder = BookNotesCompanion Function({
  Value<String> id,
  Value<String> bookId,
  Value<String> noteType,
  Value<String> content,
  Value<int?> pageNumber,
  Value<int?> paragraphIndex,
  Value<String?> highlightColor,
  Value<String?> annotation,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$BookNotesTableReferences
    extends BaseReferences<_$AppDatabase, $BookNotesTable, BookNote> {
  $$BookNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books
      .createAlias($_aliasNameGenerator(db.bookNotes.bookId, db.books.id));

  $$BooksTableProcessedTableManager get bookId {
    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id($_item.bookId));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BookNotesTableFilterComposer
    extends Composer<_$AppDatabase, $BookNotesTable> {
  $$BookNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get noteType => $composableBuilder(
      column: $table.noteType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paragraphIndex => $composableBuilder(
      column: $table.paragraphIndex,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get highlightColor => $composableBuilder(
      column: $table.highlightColor,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get annotation => $composableBuilder(
      column: $table.annotation, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $BookNotesTable> {
  $$BookNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get noteType => $composableBuilder(
      column: $table.noteType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paragraphIndex => $composableBuilder(
      column: $table.paragraphIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get highlightColor => $composableBuilder(
      column: $table.highlightColor,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get annotation => $composableBuilder(
      column: $table.annotation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookNotesTable> {
  $$BookNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteType =>
      $composableBuilder(column: $table.noteType, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);

  GeneratedColumn<int> get paragraphIndex => $composableBuilder(
      column: $table.paragraphIndex, builder: (column) => column);

  GeneratedColumn<String> get highlightColor => $composableBuilder(
      column: $table.highlightColor, builder: (column) => column);

  GeneratedColumn<String> get annotation => $composableBuilder(
      column: $table.annotation, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookNotesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BookNotesTable,
    BookNote,
    $$BookNotesTableFilterComposer,
    $$BookNotesTableOrderingComposer,
    $$BookNotesTableAnnotationComposer,
    $$BookNotesTableCreateCompanionBuilder,
    $$BookNotesTableUpdateCompanionBuilder,
    (BookNote, $$BookNotesTableReferences),
    BookNote,
    PrefetchHooks Function({bool bookId})> {
  $$BookNotesTableTableManager(_$AppDatabase db, $BookNotesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> bookId = const Value.absent(),
            Value<String> noteType = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<int?> pageNumber = const Value.absent(),
            Value<int?> paragraphIndex = const Value.absent(),
            Value<String?> highlightColor = const Value.absent(),
            Value<String?> annotation = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BookNotesCompanion(
            id: id,
            bookId: bookId,
            noteType: noteType,
            content: content,
            pageNumber: pageNumber,
            paragraphIndex: paragraphIndex,
            highlightColor: highlightColor,
            annotation: annotation,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String bookId,
            required String noteType,
            required String content,
            Value<int?> pageNumber = const Value.absent(),
            Value<int?> paragraphIndex = const Value.absent(),
            Value<String?> highlightColor = const Value.absent(),
            Value<String?> annotation = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BookNotesCompanion.insert(
            id: id,
            bookId: bookId,
            noteType: noteType,
            content: content,
            pageNumber: pageNumber,
            paragraphIndex: paragraphIndex,
            highlightColor: highlightColor,
            annotation: annotation,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$BookNotesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $$BookNotesTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$BookNotesTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$BookNotesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BookNotesTable,
    BookNote,
    $$BookNotesTableFilterComposer,
    $$BookNotesTableOrderingComposer,
    $$BookNotesTableAnnotationComposer,
    $$BookNotesTableCreateCompanionBuilder,
    $$BookNotesTableUpdateCompanionBuilder,
    (BookNote, $$BookNotesTableReferences),
    BookNote,
    PrefetchHooks Function({bool bookId})>;
typedef $$BookShelvesTableCreateCompanionBuilder = BookShelvesCompanion
    Function({
  required String bookId,
  required String shelfId,
  Value<int> rowid,
});
typedef $$BookShelvesTableUpdateCompanionBuilder = BookShelvesCompanion
    Function({
  Value<String> bookId,
  Value<String> shelfId,
  Value<int> rowid,
});

final class $$BookShelvesTableReferences
    extends BaseReferences<_$AppDatabase, $BookShelvesTable, BookShelf> {
  $$BookShelvesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books
      .createAlias($_aliasNameGenerator(db.bookShelves.bookId, db.books.id));

  $$BooksTableProcessedTableManager get bookId {
    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id($_item.bookId));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ShelvesTable _shelfIdTable(_$AppDatabase db) => db.shelves
      .createAlias($_aliasNameGenerator(db.bookShelves.shelfId, db.shelves.id));

  $$ShelvesTableProcessedTableManager get shelfId {
    final manager = $$ShelvesTableTableManager($_db, $_db.shelves)
        .filter((f) => f.id($_item.shelfId));
    final item = $_typedResult.readTableOrNull(_shelfIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BookShelvesTableFilterComposer
    extends Composer<_$AppDatabase, $BookShelvesTable> {
  $$BookShelvesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShelvesTableFilterComposer get shelfId {
    final $$ShelvesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shelfId,
        referencedTable: $db.shelves,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelvesTableFilterComposer(
              $db: $db,
              $table: $db.shelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookShelvesTableOrderingComposer
    extends Composer<_$AppDatabase, $BookShelvesTable> {
  $$BookShelvesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShelvesTableOrderingComposer get shelfId {
    final $$ShelvesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shelfId,
        referencedTable: $db.shelves,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelvesTableOrderingComposer(
              $db: $db,
              $table: $db.shelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookShelvesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookShelvesTable> {
  $$BookShelvesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ShelvesTableAnnotationComposer get shelfId {
    final $$ShelvesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.shelfId,
        referencedTable: $db.shelves,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ShelvesTableAnnotationComposer(
              $db: $db,
              $table: $db.shelves,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookShelvesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BookShelvesTable,
    BookShelf,
    $$BookShelvesTableFilterComposer,
    $$BookShelvesTableOrderingComposer,
    $$BookShelvesTableAnnotationComposer,
    $$BookShelvesTableCreateCompanionBuilder,
    $$BookShelvesTableUpdateCompanionBuilder,
    (BookShelf, $$BookShelvesTableReferences),
    BookShelf,
    PrefetchHooks Function({bool bookId, bool shelfId})> {
  $$BookShelvesTableTableManager(_$AppDatabase db, $BookShelvesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookShelvesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookShelvesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookShelvesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> bookId = const Value.absent(),
            Value<String> shelfId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BookShelvesCompanion(
            bookId: bookId,
            shelfId: shelfId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String bookId,
            required String shelfId,
            Value<int> rowid = const Value.absent(),
          }) =>
              BookShelvesCompanion.insert(
            bookId: bookId,
            shelfId: shelfId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$BookShelvesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false, shelfId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $$BookShelvesTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$BookShelvesTableReferences._bookIdTable(db).id,
                  ) as T;
                }
                if (shelfId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.shelfId,
                    referencedTable:
                        $$BookShelvesTableReferences._shelfIdTable(db),
                    referencedColumn:
                        $$BookShelvesTableReferences._shelfIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$BookShelvesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BookShelvesTable,
    BookShelf,
    $$BookShelvesTableFilterComposer,
    $$BookShelvesTableOrderingComposer,
    $$BookShelvesTableAnnotationComposer,
    $$BookShelvesTableCreateCompanionBuilder,
    $$BookShelvesTableUpdateCompanionBuilder,
    (BookShelf, $$BookShelvesTableReferences),
    BookShelf,
    PrefetchHooks Function({bool bookId, bool shelfId})>;
typedef $$ReadCyclesTableCreateCompanionBuilder = ReadCyclesCompanion Function({
  required String id,
  required String bookId,
  Value<int> cycleNumber,
  Value<int?> startedAt,
  Value<int?> finishedAt,
  Value<double?> rating,
  Value<String?> notes,
  required int createdAt,
  Value<int> rowid,
});
typedef $$ReadCyclesTableUpdateCompanionBuilder = ReadCyclesCompanion Function({
  Value<String> id,
  Value<String> bookId,
  Value<int> cycleNumber,
  Value<int?> startedAt,
  Value<int?> finishedAt,
  Value<double?> rating,
  Value<String?> notes,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$ReadCyclesTableReferences
    extends BaseReferences<_$AppDatabase, $ReadCyclesTable, ReadCycle> {
  $$ReadCyclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books
      .createAlias($_aliasNameGenerator(db.readCycles.bookId, db.books.id));

  $$BooksTableProcessedTableManager get bookId {
    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id($_item.bookId));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ReadCyclesTableFilterComposer
    extends Composer<_$AppDatabase, $ReadCyclesTable> {
  $$ReadCyclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cycleNumber => $composableBuilder(
      column: $table.cycleNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadCyclesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadCyclesTable> {
  $$ReadCyclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cycleNumber => $composableBuilder(
      column: $table.cycleNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadCyclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadCyclesTable> {
  $$ReadCyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cycleNumber => $composableBuilder(
      column: $table.cycleNumber, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadCyclesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReadCyclesTable,
    ReadCycle,
    $$ReadCyclesTableFilterComposer,
    $$ReadCyclesTableOrderingComposer,
    $$ReadCyclesTableAnnotationComposer,
    $$ReadCyclesTableCreateCompanionBuilder,
    $$ReadCyclesTableUpdateCompanionBuilder,
    (ReadCycle, $$ReadCyclesTableReferences),
    ReadCycle,
    PrefetchHooks Function({bool bookId})> {
  $$ReadCyclesTableTableManager(_$AppDatabase db, $ReadCyclesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadCyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadCyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadCyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> bookId = const Value.absent(),
            Value<int> cycleNumber = const Value.absent(),
            Value<int?> startedAt = const Value.absent(),
            Value<int?> finishedAt = const Value.absent(),
            Value<double?> rating = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadCyclesCompanion(
            id: id,
            bookId: bookId,
            cycleNumber: cycleNumber,
            startedAt: startedAt,
            finishedAt: finishedAt,
            rating: rating,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String bookId,
            Value<int> cycleNumber = const Value.absent(),
            Value<int?> startedAt = const Value.absent(),
            Value<int?> finishedAt = const Value.absent(),
            Value<double?> rating = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadCyclesCompanion.insert(
            id: id,
            bookId: bookId,
            cycleNumber: cycleNumber,
            startedAt: startedAt,
            finishedAt: finishedAt,
            rating: rating,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ReadCyclesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $$ReadCyclesTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$ReadCyclesTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ReadCyclesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReadCyclesTable,
    ReadCycle,
    $$ReadCyclesTableFilterComposer,
    $$ReadCyclesTableOrderingComposer,
    $$ReadCyclesTableAnnotationComposer,
    $$ReadCyclesTableCreateCompanionBuilder,
    $$ReadCyclesTableUpdateCompanionBuilder,
    (ReadCycle, $$ReadCyclesTableReferences),
    ReadCycle,
    PrefetchHooks Function({bool bookId})>;
typedef $$ReadingChallengesTableCreateCompanionBuilder
    = ReadingChallengesCompanion Function({
  required String id,
  required String title,
  Value<String?> description,
  Value<String> metricType,
  required int targetValue,
  required int startDateMs,
  required int endDateMs,
  Value<String?> filterFormat,
  Value<String?> filterShelfId,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$ReadingChallengesTableUpdateCompanionBuilder
    = ReadingChallengesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String?> description,
  Value<String> metricType,
  Value<int> targetValue,
  Value<int> startDateMs,
  Value<int> endDateMs,
  Value<String?> filterFormat,
  Value<String?> filterShelfId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$ReadingChallengesTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingChallengesTable> {
  $$ReadingChallengesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metricType => $composableBuilder(
      column: $table.metricType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetValue => $composableBuilder(
      column: $table.targetValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startDateMs => $composableBuilder(
      column: $table.startDateMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endDateMs => $composableBuilder(
      column: $table.endDateMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filterFormat => $composableBuilder(
      column: $table.filterFormat, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filterShelfId => $composableBuilder(
      column: $table.filterShelfId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$ReadingChallengesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingChallengesTable> {
  $$ReadingChallengesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metricType => $composableBuilder(
      column: $table.metricType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetValue => $composableBuilder(
      column: $table.targetValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startDateMs => $composableBuilder(
      column: $table.startDateMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endDateMs => $composableBuilder(
      column: $table.endDateMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filterFormat => $composableBuilder(
      column: $table.filterFormat,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filterShelfId => $composableBuilder(
      column: $table.filterShelfId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$ReadingChallengesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingChallengesTable> {
  $$ReadingChallengesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get metricType => $composableBuilder(
      column: $table.metricType, builder: (column) => column);

  GeneratedColumn<int> get targetValue => $composableBuilder(
      column: $table.targetValue, builder: (column) => column);

  GeneratedColumn<int> get startDateMs => $composableBuilder(
      column: $table.startDateMs, builder: (column) => column);

  GeneratedColumn<int> get endDateMs =>
      $composableBuilder(column: $table.endDateMs, builder: (column) => column);

  GeneratedColumn<String> get filterFormat => $composableBuilder(
      column: $table.filterFormat, builder: (column) => column);

  GeneratedColumn<String> get filterShelfId => $composableBuilder(
      column: $table.filterShelfId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ReadingChallengesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReadingChallengesTable,
    ReadingChallenge,
    $$ReadingChallengesTableFilterComposer,
    $$ReadingChallengesTableOrderingComposer,
    $$ReadingChallengesTableAnnotationComposer,
    $$ReadingChallengesTableCreateCompanionBuilder,
    $$ReadingChallengesTableUpdateCompanionBuilder,
    (
      ReadingChallenge,
      BaseReferences<_$AppDatabase, $ReadingChallengesTable, ReadingChallenge>
    ),
    ReadingChallenge,
    PrefetchHooks Function()> {
  $$ReadingChallengesTableTableManager(
      _$AppDatabase db, $ReadingChallengesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingChallengesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingChallengesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingChallengesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String> metricType = const Value.absent(),
            Value<int> targetValue = const Value.absent(),
            Value<int> startDateMs = const Value.absent(),
            Value<int> endDateMs = const Value.absent(),
            Value<String?> filterFormat = const Value.absent(),
            Value<String?> filterShelfId = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadingChallengesCompanion(
            id: id,
            title: title,
            description: description,
            metricType: metricType,
            targetValue: targetValue,
            startDateMs: startDateMs,
            endDateMs: endDateMs,
            filterFormat: filterFormat,
            filterShelfId: filterShelfId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            Value<String?> description = const Value.absent(),
            Value<String> metricType = const Value.absent(),
            required int targetValue,
            required int startDateMs,
            required int endDateMs,
            Value<String?> filterFormat = const Value.absent(),
            Value<String?> filterShelfId = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReadingChallengesCompanion.insert(
            id: id,
            title: title,
            description: description,
            metricType: metricType,
            targetValue: targetValue,
            startDateMs: startDateMs,
            endDateMs: endDateMs,
            filterFormat: filterFormat,
            filterShelfId: filterShelfId,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReadingChallengesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReadingChallengesTable,
    ReadingChallenge,
    $$ReadingChallengesTableFilterComposer,
    $$ReadingChallengesTableOrderingComposer,
    $$ReadingChallengesTableAnnotationComposer,
    $$ReadingChallengesTableCreateCompanionBuilder,
    $$ReadingChallengesTableUpdateCompanionBuilder,
    (
      ReadingChallenge,
      BaseReferences<_$AppDatabase, $ReadingChallengesTable, ReadingChallenge>
    ),
    ReadingChallenge,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$ShelvesTableTableManager get shelves =>
      $$ShelvesTableTableManager(_db, _db.shelves);
  $$ShelfItemsTableTableManager get shelfItems =>
      $$ShelfItemsTableTableManager(_db, _db.shelfItems);
  $$ReadingSessionsTableTableManager get readingSessions =>
      $$ReadingSessionsTableTableManager(_db, _db.readingSessions);
  $$BookNotesTableTableManager get bookNotes =>
      $$BookNotesTableTableManager(_db, _db.bookNotes);
  $$BookShelvesTableTableManager get bookShelves =>
      $$BookShelvesTableTableManager(_db, _db.bookShelves);
  $$ReadCyclesTableTableManager get readCycles =>
      $$ReadCyclesTableTableManager(_db, _db.readCycles);
  $$ReadingChallengesTableTableManager get readingChallenges =>
      $$ReadingChallengesTableTableManager(_db, _db.readingChallenges);
}
