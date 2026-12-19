import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/cover_cache_manager.dart';
import '../../../data/local/database.dart';
import '../../../data/services/csv_import_service.dart';
import '../../../data/services/diagnostic_log_service.dart';
import '../../../data/services/google_drive_backup_service.dart';
import '../../../data/services/revenuecat_service.dart';
import '../../../data/services/shelf_widget_service.dart';
import '../bookshelf/manage_shelves_screen.dart';
import 'diagnostic_logs_screen.dart';
import 'dialogs/gift_redeem_dialog.dart';
import 'dialogs/pro_paywall_sheet.dart';
import 'dialogs/rsbk_conflict_review_sheet.dart';
import 'widgets/pro_status_banner.dart';

/// Screen managing Google Drive Cloud Sync (Pro), Local Backup Export/Import (.rsbk & .zip),
/// Storage Management, and Settings.
class SettingsBackupScreen extends ConsumerStatefulWidget {
  /// Optional override used by tests to simulate release (`false`) vs debug (`true`) builds.
  final bool? debugModeOverride;

  const SettingsBackupScreen({
    super.key,
    this.debugModeOverride,
  });

  @override
  ConsumerState<SettingsBackupScreen> createState() =>
      _SettingsBackupScreenState();
}

class _SettingsBackupScreenState extends ConsumerState<SettingsBackupScreen> {
  bool _isBackingUp = false;
  int _creatorTapCount = 0;
  int _dbSizeBytes = 0;
  int _coverCacheSizeBytes = 0;

  @override
  void initState() {
    super.initState();
    _refreshStorageStats();
  }

  Future<void> _refreshStorageStats() async {
    try {
      final appDocs = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(appDocs.path, 'app_database.sqlite'));
      final dbBytes = dbFile.existsSync() ? dbFile.lengthSync() : 0;

      final coverCache = ref.read(coverCacheManagerProvider);
      final cacheBytes = await coverCache.getCacheSizeBytes();

      if (mounted) {
        setState(() {
          _dbSizeBytes = dbBytes;
          _coverCacheSizeBytes = cacheBytes;
        });
      }
    } catch (_) {}
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _handleGoogleDriveBackup() async {
    final isPro = ref.read(isProUserProvider);
    if (!isPro) {
      ProPaywallSheet.show(
        context,
        'Google Drive Cloud Sync',
        debugModeOverride: widget.debugModeOverride,
      );
      return;
    }

    setState(() => _isBackingUp = true);
    final backupService = ref.read(googleDriveBackupServiceProvider);
    final db = ref.read(appDatabaseProvider);

    final result = await backupService.createAndUploadRsbkBackup(db: db);
    setState(() => _isBackingUp = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    }
  }

  Future<void> _handleGoogleDriveRestore() async {
    final isPro = ref.read(isProUserProvider);
    if (!isPro) {
      ProPaywallSheet.show(
        context,
        'Google Drive Cloud Restore',
        debugModeOverride: widget.debugModeOverride,
      );
      return;
    }

    setState(() => _isBackingUp = true);
    final backupService = ref.read(googleDriveBackupServiceProvider);
    final db = ref.read(appDatabaseProvider);

    final downloaded = await backupService.downloadLatestRsbkSnapshot();
    if (downloaded.snapshot == null) {
      setState(() => _isBackingUp = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(downloaded.message)),
        );
      }
      return;
    }

    final preview =
        await backupService.previewSnapshot(db, downloaded.snapshot!);
    setState(() => _isBackingUp = false);
    if (!mounted) return;

    final decision = await RsbkConflictReviewSheet.show(
      context,
      preview: preview,
    );
    if (decision == null || !mounted) return;

    setState(() => _isBackingUp = true);
    final result = await backupService.applySnapshot(
      db,
      downloaded.snapshot!,
      mode: decision.mode,
      bookDecisions: decision.bookDecisions,
    );
    setState(() => _isBackingUp = false);
    await _refreshStorageStats();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cloud snapshot restored: ${result.booksMerged} books merged.',
          ),
        ),
      );
    }
  }

  /// Resolves an export destination across mobile share-sheet temp files and
  /// desktop save dialogs, returning `null` if the user cancelled.
  Future<File?> _pickExportDestination(String filename) async {
    if (Platform.isAndroid || Platform.isIOS) {
      final tempDir = await getTemporaryDirectory();
      return File(p.join(tempDir.path, filename));
    }
    final FileSaveLocation? result = await getSaveLocation(
      suggestedName: filename,
    );
    if (result == null) return null;
    return File(result.path);
  }

  /// Dispatches the exported [file] to the system share sheet on mobile or
  /// confirms the saved path in a SnackBar on desktop.
  Future<void> _deliverExportedFile(
    File file, {
    required String mimeType,
    required String shareText,
    required String desktopMessage,
  }) async {
    if (Platform.isAndroid || Platform.isIOS) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mimeType)],
          text: shareText,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(desktopMessage)),
      );
    }
  }

  Future<void> _handleRsbkExport() async {
    try {
      final filename =
          'readsanctuary_snapshot_${DateTime.now().millisecondsSinceEpoch}.rsbk';
      final targetFile = await _pickExportDestination(filename);
      if (targetFile == null) return;

      setState(() => _isBackingUp = true);
      final backupService = ref.read(googleDriveBackupServiceProvider);
      final db = ref.read(appDatabaseProvider);

      await backupService.exportLocalRsbk(
        db: db,
        targetFile: targetFile,
      );

      setState(() => _isBackingUp = false);

      await _deliverExportedFile(
        targetFile,
        mimeType: 'application/gzip',
        shareText: 'ReadSanctuary Versioned Snapshot (.rsbk) 📚',
        desktopMessage: 'Exported snapshot to ${targetFile.path}',
      );
    } catch (e, st) {
      setState(() => _isBackingUp = false);
      await ref.read(diagnosticLogServiceProvider).error(
            'SettingsBackup',
            'RSBK export failed',
            error: e,
            stackTrace: st,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _handleRsbkImport() async {
    try {
      const typeGroup = XTypeGroup(
        label: 'ReadSanctuary Backup (.rsbk)',
        extensions: ['rsbk', 'gz'],
      );
      final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
      if (file == null) return;
      if (!mounted) return;

      final backupService = ref.read(googleDriveBackupServiceProvider);
      final db = ref.read(appDatabaseProvider);

      setState(() => _isBackingUp = true);
      final snapshot =
          await backupService.readLocalRsbkSnapshot(File(file.path));
      final preview = await backupService.previewSnapshot(db, snapshot);
      setState(() => _isBackingUp = false);
      if (!mounted) return;

      final decision = await RsbkConflictReviewSheet.show(
        context,
        preview: preview,
      );
      if (decision == null || !mounted) return;

      setState(() => _isBackingUp = true);
      final result = await backupService.applySnapshot(
        db,
        snapshot,
        mode: decision.mode,
        bookDecisions: decision.bookDecisions,
      );

      setState(() => _isBackingUp = false);
      await _refreshStorageStats();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      }
    } catch (e, st) {
      setState(() => _isBackingUp = false);
      await ref.read(diagnosticLogServiceProvider).error(
            'SettingsBackup',
            'RSBK restore failed',
            error: e,
            stackTrace: st,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    }
  }

  Future<void> _handleLocalExport() async {
    try {
      final filename =
          'readsanctuary_backup_${DateTime.now().millisecondsSinceEpoch}.zip';
      final targetFile = await _pickExportDestination(filename);
      if (targetFile == null) return;

      setState(() => _isBackingUp = true);
      final backupService = ref.read(googleDriveBackupServiceProvider);
      final db = ref.read(appDatabaseProvider);

      await backupService.exportLocalBackup(
        db: db,
        targetFile: targetFile,
      );

      setState(() => _isBackingUp = false);

      await _deliverExportedFile(
        targetFile,
        mimeType: 'application/zip',
        shareText: 'ReadSanctuary Library Backup Archive 📚',
        desktopMessage: 'Exported backup to ${targetFile.path}',
      );
    } catch (e, st) {
      setState(() => _isBackingUp = false);
      await ref.read(diagnosticLogServiceProvider).error(
            'SettingsBackup',
            'ZIP backup export failed',
            error: e,
            stackTrace: st,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _handleLocalRestore() async {
    try {
      const typeGroup = XTypeGroup(
        label: 'ZIP Archive',
        extensions: ['zip'],
      );
      final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
      if (file == null) return;
      if (!mounted) return;

      setState(() => _isBackingUp = true);
      final backupService = ref.read(googleDriveBackupServiceProvider);

      final manifest = await backupService.importLocalBackup(
        sourceZipFile: File(file.path),
        ref: ref,
      );

      setState(() => _isBackingUp = false);
      await _refreshStorageStats();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Library restored from archive (${manifest.bookCount} books)! 📚✨',
            ),
          ),
        );
      }
    } catch (e, st) {
      setState(() => _isBackingUp = false);
      await ref.read(diagnosticLogServiceProvider).error(
            'SettingsBackup',
            'ZIP backup restore failed',
            error: e,
            stackTrace: st,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    }
  }

  Future<void> _handleCsvImport() async {
    try {
      const typeGroup = XTypeGroup(
        label: 'CSV File',
        extensions: ['csv'],
      );
      final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
      if (file == null) return;
      if (!mounted) return;

      final content = await file.readAsString();
      final csvService = ref.read(csvImportServiceProvider);
      final db = ref.read(appDatabaseProvider);
      var parseResult = await csvService.parseAndDeduplicateCsv(
        content,
        bookDao: db.bookDao,
        strategy: CsvDuplicateStrategy.flag,
      );

      if (parseResult.books.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No books parsed from CSV.')),
          );
        }
        return;
      }

      if (parseResult.duplicateCount > 0 && mounted) {
        final choice = await showDialog<CsvDuplicateStrategy>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Duplicates Detected'),
            content: Text(
              '${parseResult.duplicateCount} book(s) in this CSV already match books in your library.\n\nHow would you like to proceed?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(null),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(ctx).pop(CsvDuplicateStrategy.allow),
                child: const Text('Import All'),
              ),
              ElevatedButton(
                onPressed: () =>
                    Navigator.of(ctx).pop(CsvDuplicateStrategy.skip),
                child: const Text('Skip Duplicates'),
              ),
            ],
          ),
        );
        if (choice == null) return;
        if (choice == CsvDuplicateStrategy.skip) {
          parseResult = await csvService.parseAndDeduplicateCsv(
            content,
            bookDao: db.bookDao,
            strategy: CsvDuplicateStrategy.skip,
          );
          if (parseResult.books.isEmpty) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content:
                        Text('All CSV entries were already in your library.')),
              );
            }
            return;
          }
        }
      }

      await db.bookDao.insertBooks(parseResult.books);

      var shelves = await db.shelfDao.getAllShelves();
      if (shelves.isEmpty) {
        await db.shelfDao.insertShelf(
          ShelvesCompanion.insert(
            id: 'default-shelf-imported',
            name: 'Imported Library',
            sortOrder: 0,
          ),
        );
        shelves = await db.shelfDao.getAllShelves();
      }

      final targetShelfId = shelves.first.id;
      final existingItems = await db.shelfDao.getItemsForShelf(targetShelfId);
      const uuid = Uuid();
      final shelfItems = <ShelfItemsCompanion>[];

      for (int i = 0; i < parseResult.books.length; i++) {
        final b = parseResult.books[i];
        shelfItems.add(
          ShelfItemsCompanion.insert(
            id: uuid.v4(),
            shelfId: targetShelfId,
            itemType: 'book',
            bookId: drift.Value(b.id.value),
            positionIndex: existingItems.length + i,
          ),
        );
      }
      await db.shelfDao.insertShelfItems(shelfItems);
      await _refreshStorageStats();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Imported ${parseResult.successCount} books from CSV! 📚',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV import error: $e')),
        );
      }
    }
  }

  Future<void> _handleCsvExport() async {
    try {
      final filename =
          'readsanctuary_library_${DateTime.now().millisecondsSinceEpoch}.csv';
      final targetFile = await _pickExportDestination(filename);
      if (targetFile == null) return;

      final db = ref.read(appDatabaseProvider);
      final books = await db.bookDao.getAllBooks();

      final csvService = ref.read(csvImportServiceProvider);
      final csvString = csvService.exportToCsv(books);

      await targetFile.writeAsString(csvString);

      await _deliverExportedFile(
        targetFile,
        mimeType: 'text/csv',
        shareText: 'ReadSanctuary Books CSV Export 📄',
        desktopMessage: 'Exported ${books.length} books to ${targetFile.path}',
      );

      if ((Platform.isAndroid || Platform.isIOS) && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Exported ${books.length} books to CSV! 📄'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV export failed: $e')),
        );
      }
    }
  }

  bool get _isDebugEnabled => widget.debugModeOverride ?? kDebugMode;

  void _onVersionTapped() async {
    _creatorTapCount++;
    if (_creatorTapCount >= 7) {
      _creatorTapCount = 0;

      // Release builds only expose standard voucher redemption; debug toggles require kDebugMode.
      if (!_isDebugEnabled) {
        await GiftRedeemDialog.show(context);
        return;
      }

      final isPro = ref.read(isProUserProvider);
      if (isPro) {
        final source =
            ref.read(isProUserProvider.notifier).unlockSource ?? 'unknown';
        final reset = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Creator Debug Menu 🛠️'),
            content: Text(
              'ReadSanctuary Pro is currently ACTIVE.\nUnlock Source: $source\n\nWould you like to reset back to Free tier for testing?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Keep Pro'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Reset to Free',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
        if (reset == true) {
          await ref.read(isProUserProvider.notifier).resetProStatus();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Reset to Free tier.')),
            );
          }
        }
      } else {
        await GiftRedeemDialog.show(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(isProUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Data Backup'),
      ),
      body: _isBackingUp
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Processing backup operation...'),
                ],
              ),
            )
          : ListView(
              children: [
                ProStatusBanner(
                  isPro: isPro,
                  onTap: !isPro
                      ? () => ProPaywallSheet.show(
                            context,
                            'ReadSanctuary Pro',
                            debugModeOverride: widget.debugModeOverride,
                          )
                      : null,
                ),

                ListTile(
                  leading: const Icon(Icons.card_giftcard, color: Colors.amber),
                  title: const Text('Redeem Gift Code / Voucher'),
                  subtitle: Text(isPro
                      ? 'Pro is active on this device (${ref.watch(isProUserProvider.notifier).unlockSource ?? "unlocked"})'
                      : 'Have a promotional key or gift pass? Enter it here'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => GiftRedeemDialog.show(context),
                ),

                ListTile(
                  leading: const Icon(Icons.restore_page_outlined,
                      color: Colors.amber),
                  title: const Text('Restore Store Purchases'),
                  subtitle: const Text(
                      'Re-sync previous App Store or Google Play Pro entitlements'),
                  onTap: () async {
                    final result = await ref
                        .read(isProUserProvider.notifier)
                        .restorePurchasesDetailed();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result.message)),
                      );
                    }
                  },
                ),

                const Divider(),

                // Storage & Cache Analytics
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'STORAGE & LOCAL CACHE',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF616161)),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.storage_outlined,
                      color: Colors.blueGrey),
                  title: const Text('Local Database Size'),
                  subtitle: Text(_formatBytes(_dbSizeBytes)),
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    tooltip: 'Refresh Storage Statistics',
                    onPressed: _refreshStorageStats,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.image_outlined, color: Colors.teal),
                  title: const Text('Offline Cover Cache'),
                  subtitle: Text(_formatBytes(_coverCacheSizeBytes)),
                  trailing: TextButton(
                    onPressed: () async {
                      await ref
                          .read(coverCacheManagerProvider)
                          .clearCoverCache();
                      await _refreshStorageStats();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cover cache cleared.')),
                        );
                      }
                    },
                    child: const Text('Clear'),
                  ),
                ),
                ListTile(
                  leading:
                      const Icon(Icons.manage_search, color: Colors.indigo),
                  title: const Text('Rebuild Search Index (FTS5)'),
                  subtitle: const Text(
                      'Repair full-text search index across titles, notes & descriptions'),
                  trailing: TextButton(
                    onPressed: () async {
                      await ref.read(bookDaoProvider).rebuildFtsIndex();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Search index rebuilt! 🔍')),
                        );
                      }
                    },
                    child: const Text('Rebuild'),
                  ),
                ),
                ListTile(
                  leading:
                      const Icon(Icons.category_outlined, color: Colors.purple),
                  title: const Text('Manage Shelves & Categories'),
                  subtitle: const Text('Reorder or edit custom shelves'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const ManageShelvesScreen()),
                  ),
                ),

                const Divider(),

                // Google Drive Sync (Pro)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'CLOUD SYNC (PRO)',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF616161)),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined,
                      color: Colors.blue),
                  title: const Text('Google Drive AppData Backup'),
                  subtitle: const Text(
                      'Automated sandbox sync with 5-snapshot retention'),
                  trailing: isPro
                      ? null
                      : const Icon(Icons.lock, size: 18, color: Colors.amber),
                  onTap: _handleGoogleDriveBackup,
                ),
                ListTile(
                  leading: const Icon(Icons.cloud_download_outlined,
                      color: Colors.blue),
                  title: const Text('Google Drive Restore'),
                  subtitle: const Text('Smart-merge newest cloud snapshot'),
                  trailing: isPro
                      ? null
                      : const Icon(Icons.lock, size: 18, color: Colors.amber),
                  onTap: _handleGoogleDriveRestore,
                ),

                const Divider(),

                // 100% Free Local Backup (Anti-Lock-In)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'PORTABLE BACKUPS (100% FREE & OPEN)',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF616161)),
                  ),
                ),
                ListTile(
                  leading:
                      const Icon(Icons.save_alt_outlined, color: Colors.green),
                  title: const Text('Export .RSBK Snapshot'),
                  subtitle:
                      const Text('Portable Gzipped versioned JSON snapshot'),
                  onTap: _handleRsbkExport,
                ),
                ListTile(
                  leading:
                      const Icon(Icons.restore_outlined, color: Colors.green),
                  title: const Text('Import & Merge .RSBK Snapshot'),
                  subtitle:
                      const Text('Smart idempotent merge (Last-Write-Wins)'),
                  onTap: _handleRsbkImport,
                ),
                ListTile(
                  leading: const Icon(Icons.folder_zip_outlined,
                      color: Colors.blueGrey),
                  title: const Text('Export Local .ZIP Backup'),
                  subtitle:
                      const Text('SQLite database + covers + spines archive'),
                  onTap: _handleLocalExport,
                ),
                ListTile(
                  leading: const Icon(Icons.unarchive_outlined,
                      color: Colors.blueGrey),
                  title: const Text('Restore Local .ZIP Backup'),
                  subtitle: const Text(
                      'Restore whole library from .zip archive file'),
                  onTap: _handleLocalRestore,
                ),
                ListTile(
                  leading: const Icon(Icons.file_upload_outlined,
                      color: Colors.teal),
                  title: const Text('Import Goodreads / StoryGraph CSV'),
                  subtitle: const Text('Migrate reading history and ratings'),
                  onTap: _handleCsvImport,
                ),
                ListTile(
                  leading: const Icon(Icons.file_download_outlined,
                      color: Colors.teal),
                  title: const Text('Export Library to CSV'),
                  subtitle: const Text('Export books, authors, and ratings'),
                  onTap: _handleCsvExport,
                ),

                const Divider(),

                // Home Screen Widget
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'HOME SCREEN WIDGET',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF616161)),
                  ),
                ),
                ListTile(
                  leading:
                      const Icon(Icons.widgets_outlined, color: Colors.amber),
                  title: const Text('Refresh Home Screen Widget'),
                  subtitle: const Text(
                      'Re-renders shelf layout to launcher AppWidget'),
                  trailing: const Icon(Icons.refresh, size: 20),
                  onTap: () async {
                    final widgetService = ref.read(shelfWidgetServiceProvider);
                    final success = await widgetService.updateWidget();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success
                              ? 'Home Screen Widget refreshed! 📚✨'
                              : 'Could not update widget on this device'),
                        ),
                      );
                    }
                  },
                ),

                const Divider(),

                // Diagnostics & Local Support Logs
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'DIAGNOSTICS & SUPPORT',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF616161)),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined,
                      color: Colors.brown),
                  title: const Text('Diagnostic Error Logs'),
                  subtitle: const Text(
                      'Inspect or export local privacy-safe logs (zero tracking SDKs)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DiagnosticLogsScreen(),
                    ),
                  ),
                ),

                const Divider(),

                // Footer with Creator Easter Egg
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(
                    child: InkWell(
                      onTap: _onVersionTapped,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(
                              'ReadSanctuary v1.3.0',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Local-First • Offline-First • Open SQLite',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
