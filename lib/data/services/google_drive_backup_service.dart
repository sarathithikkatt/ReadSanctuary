import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../backup/backup_deserializer.dart';
import '../backup/backup_diff_preview.dart';
import '../backup/backup_serializer.dart';
import '../backup/models/backup_snapshot_dto.dart';
import '../backup/restore_backup_service.dart';
import '../local/database.dart';
import 'backup_archive_service.dart';

/// Single file entry inside `media_manifest.json`.
class MediaManifestEntry {
  final String relativePath;
  final String sha256;
  final int sizeBytes;
  final int modifiedAt;

  const MediaManifestEntry({
    required this.relativePath,
    required this.sha256,
    this.sizeBytes = 0,
    this.modifiedAt = 0,
  });

  /// Whether this file is an attached eBook or PDF document rather than image/prop media.
  bool get isEbook {
    final lower = relativePath.toLowerCase();
    return lower.startsWith('pdfs/') ||
        lower.endsWith('.pdf') ||
        lower.endsWith('.epub') ||
        lower.endsWith('.epub3') ||
        lower.endsWith('.mobi') ||
        lower.endsWith('.azw3') ||
        lower.endsWith('.cbz');
  }

  Map<String, dynamic> toJson() => {
        'relative_path': relativePath,
        'sha256': sha256,
        'size_bytes': sizeBytes,
        'modified_at': modifiedAt,
      };

  factory MediaManifestEntry.fromJson(Map<String, dynamic> json) {
    return MediaManifestEntry(
      relativePath: json['relative_path']?.toString() ?? '',
      sha256: json['sha256']?.toString() ?? '',
      sizeBytes: (json['size_bytes'] as num?)?.toInt() ?? 0,
      modifiedAt: (json['modified_at'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Manifest (`media_manifest.json`) tracking SHA-256 digests of local/remote media files.
class MediaManifest {
  final int version;
  final int generatedAt;
  final Map<String, MediaManifestEntry> entries;

  const MediaManifest({
    this.version = 1,
    this.generatedAt = 0,
    this.entries = const {},
  });

  Map<String, dynamic> toJson() => {
        'version': version,
        'generated_at': generatedAt,
        'files': {
          for (final entry in entries.entries) entry.key: entry.value.toJson(),
        },
      };

  factory MediaManifest.fromJson(Map<String, dynamic> json) {
    final rawFiles = (json['files'] as Map<String, dynamic>?) ?? const {};
    final parsed = <String, MediaManifestEntry>{};
    for (final kv in rawFiles.entries) {
      if (kv.value is Map<String, dynamic>) {
        final item =
            MediaManifestEntry.fromJson(kv.value as Map<String, dynamic>);
        final key = item.relativePath.isNotEmpty ? item.relativePath : kv.key;
        parsed[key] = item;
      }
    }
    return MediaManifest(
      version: (json['version'] as num?)?.toInt() ?? 1,
      generatedAt: (json['generated_at'] as num?)?.toInt() ?? 0,
      entries: parsed,
    );
  }
}

/// Diff plan produced by [GoogleDriveBackupService.computeMediaSyncPlan].
class MediaSyncPlan {
  final List<String> toUpload;
  final List<String> toDownload;
  final List<String> unchanged;
  final List<String> skippedEbooks;

  const MediaSyncPlan({
    this.toUpload = const [],
    this.toDownload = const [],
    this.unchanged = const [],
    this.skippedEbooks = const [],
  });

  bool get hasChanges => toUpload.isNotEmpty || toDownload.isNotEmpty;
}

/// Result status of a Google Drive backup or restore operation.
class BackupOperationResult {
  final bool success;
  final String message;
  final BackupManifest? manifest;
  final RestoreResult? restoreResult;

  const BackupOperationResult({
    required this.success,
    required this.message,
    this.manifest,
    this.restoreResult,
  });
}

/// Service managing automated Google Drive AppData sandbox backup & restore,
/// SQLite WAL checkpointing, and local anti-lock-in ZIP/RSBK export/import.
class GoogleDriveBackupService {
  static const String backupFileName = 'readsanctuary_backup.zip';
  static const String mediaManifestFileName = 'media_manifest.json';
  static const String mediaRemotePrefix = 'media/';
  static const int maxRollingSnapshots = 5;

  /// Computes an incremental SHA-256 diff plan between [localManifest] and [remoteManifest].
  ///
  /// - Files present remotely but missing locally are scheduled in `toDownload`.
  /// - Files present locally but missing remotely or hash-mismatched remotely are scheduled
  ///   in `toUpload` (or `toDownload` when [preferRemoteOnConflict] is `true`).
  /// - Ebook/PDF files are excluded unless [includeEbooks] is `true`.
  static MediaSyncPlan computeMediaSyncPlan({
    required MediaManifest localManifest,
    required MediaManifest remoteManifest,
    bool includeEbooks = false,
    bool preferRemoteOnConflict = false,
  }) {
    final allPaths = <String>{
      ...localManifest.entries.keys,
      ...remoteManifest.entries.keys,
    }.toList()
      ..sort();

    final toUpload = <String>[];
    final toDownload = <String>[];
    final unchanged = <String>[];
    final skippedEbooks = <String>[];

    for (final relPath in allPaths) {
      final local = localManifest.entries[relPath];
      final remote = remoteManifest.entries[relPath];
      final sample = local ?? remote;
      if (sample == null) continue;

      if (!includeEbooks && sample.isEbook) {
        skippedEbooks.add(relPath);
        continue;
      }

      if (local != null && remote == null) {
        toUpload.add(relPath);
      } else if (local == null && remote != null) {
        toDownload.add(relPath);
      } else if (local != null && remote != null) {
        if (local.sha256 == remote.sha256) {
          unchanged.add(relPath);
        } else if (preferRemoteOnConflict) {
          toDownload.add(relPath);
        } else {
          toUpload.add(relPath);
        }
      }
    }

    return MediaSyncPlan(
      toUpload: toUpload,
      toDownload: toDownload,
      unchanged: unchanged,
      skippedEbooks: skippedEbooks,
    );
  }

  /// Scans [mediaDir] and computes SHA-256 digests for all files to form a [MediaManifest].
  Future<MediaManifest> buildLocalMediaManifest(Directory mediaDir) async {
    final entries = <String, MediaManifestEntry>{};
    if (!await mediaDir.exists()) {
      return MediaManifest(
        generatedAt: DateTime.now().millisecondsSinceEpoch,
        entries: entries,
      );
    }

    final entities = await mediaDir.list(recursive: true).toList();
    final files = entities.whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final rel = p.posix
          .joinAll(p.split(p.relative(file.path, from: mediaDir.path)));
      final bytes = await file.readAsBytes();
      final digest = sha256.convert(bytes).toString();
      final stat = await file.stat();
      entries[rel] = MediaManifestEntry(
        relativePath: rel,
        sha256: digest,
        sizeBytes: bytes.length,
        modifiedAt: stat.modified.millisecondsSinceEpoch,
      );
    }

    return MediaManifest(
      generatedAt: DateTime.now().millisecondsSinceEpoch,
      entries: entries,
    );
  }

  /// Incrementally syncs media files with Google Drive `appDataFolder` using `media_manifest.json`.
  Future<BackupOperationResult> syncMediaWithDrive({
    required Directory mediaDir,
    bool includeEbooks = false,
  }) async {
    try {
      var account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();

      if (account == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Google Sign-In required for media sync.',
        );
      }

      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Failed to acquire authenticated Drive client.',
        );
      }

      final driveApi = drive.DriveApi(authClient);
      final localManifest = await buildLocalMediaManifest(mediaDir);

      // 1. Fetch remote media_manifest.json if present
      final manifestQuery = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = '$mediaManifestFileName' and trashed = false",
        $fields: 'files(id, name)',
      );

      MediaManifest remoteManifest = const MediaManifest();
      String? remoteManifestFileId;
      if (manifestQuery.files != null && manifestQuery.files!.isNotEmpty) {
        remoteManifestFileId = manifestQuery.files!.first.id;
        if (remoteManifestFileId != null) {
          final media = await driveApi.files.get(
            remoteManifestFileId,
            downloadOptions: drive.DownloadOptions.fullMedia,
          ) as drive.Media;
          final chunks = <int>[];
          await for (final c in media.stream) {
            chunks.addAll(c);
          }
          final decoded = jsonDecode(utf8.decode(chunks));
          if (decoded is Map<String, dynamic>) {
            remoteManifest = MediaManifest.fromJson(decoded);
          }
        }
      }

      // 2. Compute diff plan
      final plan = computeMediaSyncPlan(
        localManifest: localManifest,
        remoteManifest: remoteManifest,
        includeEbooks: includeEbooks,
      );

      // 3. Upload changed/new local files
      for (final relPath in plan.toUpload) {
        final localFile = File(p.join(mediaDir.path, relPath));
        if (!await localFile.exists()) continue;
        final driveName = '$mediaRemotePrefix$relPath';
        final existing = await driveApi.files.list(
          spaces: 'appDataFolder',
          q: "name = '${driveName.replaceAll("'", "\\'")}' and trashed = false",
          $fields: 'files(id, name)',
        );
        final uploadMedia =
            drive.Media(localFile.openRead(), await localFile.length());
        if (existing.files != null && existing.files!.isNotEmpty) {
          await driveApi.files.update(
            drive.File(),
            existing.files!.first.id!,
            uploadMedia: uploadMedia,
          );
        } else {
          await driveApi.files.create(
            drive.File(name: driveName, parents: ['appDataFolder']),
            uploadMedia: uploadMedia,
          );
        }
      }

      // 4. Download missing local files
      for (final relPath in plan.toDownload) {
        final driveName = '$mediaRemotePrefix$relPath';
        final existing = await driveApi.files.list(
          spaces: 'appDataFolder',
          q: "name = '${driveName.replaceAll("'", "\\'")}' and trashed = false",
          $fields: 'files(id, name)',
        );
        if (existing.files == null || existing.files!.isEmpty) continue;
        final fileId = existing.files!.first.id;
        if (fileId == null) continue;
        final target = File(p.join(mediaDir.path, relPath));
        await target.parent.create(recursive: true);
        final media = await driveApi.files.get(
          fileId,
          downloadOptions: drive.DownloadOptions.fullMedia,
        ) as drive.Media;
        final sink = target.openWrite();
        await media.stream.pipe(sink);
      }

      // 5. Persist updated merged manifest back to Drive
      final mergedManifest = await buildLocalMediaManifest(mediaDir);
      final manifestBytes = utf8.encode(jsonEncode(mergedManifest.toJson()));
      final manifestMedia =
          drive.Media(Stream.value(manifestBytes), manifestBytes.length);
      if (remoteManifestFileId != null) {
        await driveApi.files.update(
          drive.File(),
          remoteManifestFileId,
          uploadMedia: manifestMedia,
        );
      } else {
        await driveApi.files.create(
          drive.File(name: mediaManifestFileName, parents: ['appDataFolder']),
          uploadMedia: manifestMedia,
        );
      }

      return BackupOperationResult(
        success: true,
        message:
            'Media synced (${plan.toUpload.length} uploaded, ${plan.toDownload.length} downloaded).',
      );
    } catch (e) {
      return BackupOperationResult(
        success: false,
        message: 'Media sync failed: $e',
      );
    }
  }

  final GoogleSignIn _googleSignIn;
  final BackupArchiveService _archiveService;
  final BackupSerializer _serializer;
  final BackupDeserializer _deserializer;
  final RestoreBackupService _restoreService;

  GoogleDriveBackupService({
    GoogleSignIn? googleSignIn,
    BackupArchiveService? archiveService,
    BackupSerializer? serializer,
    BackupDeserializer? deserializer,
    RestoreBackupService? restoreService,
  })  : _googleSignIn = googleSignIn ??
            GoogleSignIn(
              scopes: [drive.DriveApi.driveAppdataScope],
            ),
        _archiveService = archiveService ?? BackupArchiveService(),
        _serializer = serializer ?? BackupSerializer(),
        _deserializer = deserializer ?? BackupDeserializer(),
        _restoreService = restoreService ?? RestoreBackupService();

  /// Prompts user to sign in to Google.
  Future<GoogleSignInAccount?> signIn() async {
    return _googleSignIn.signIn();
  }

  /// Signs the user out of Google.
  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }

  /// Whether a user is currently signed in.
  Future<bool> isSignedIn() async {
    return _googleSignIn.isSignedIn();
  }

  /// Exports local database state to a portable Gzipped .rsbk file.
  Future<File> exportLocalRsbk({
    required AppDatabase db,
    required File targetFile,
  }) async {
    await db.checkpointWal();
    return _serializer.exportToFile(db, targetFile);
  }

  /// Parses a local .rsbk snapshot file without mutating the database.
  Future<BackupSnapshotDto> readLocalRsbkSnapshot(File sourceFile) {
    return _deserializer.deserializeFile(sourceFile);
  }

  /// Computes a non-mutating diff preview for [snapshot] against [db].
  Future<BackupDiffPreview> previewSnapshot(
    AppDatabase db,
    BackupSnapshotDto snapshot,
  ) {
    return _restoreService.computeDiffPreview(db, snapshot);
  }

  /// Applies [snapshot] to [db] using the selected [mode] and optional per-book [bookDecisions].
  Future<RestoreResult> applySnapshot(
    AppDatabase db,
    BackupSnapshotDto snapshot, {
    RestoreMode mode = RestoreMode.smartMerge,
    Map<String, ConflictResolution>? bookDecisions,
  }) {
    return _restoreService.restoreSnapshot(
      db,
      snapshot,
      mode: mode,
      bookDecisions: bookDecisions,
    );
  }

  /// Imports and smart-merges a local .rsbk file idempotently into the database.
  Future<RestoreResult> importLocalRsbk({
    required AppDatabase db,
    required File sourceFile,
    RestoreMode mode = RestoreMode.smartMerge,
    Map<String, ConflictResolution>? bookDecisions,
  }) async {
    final snapshot = await _deserializer.deserializeFile(sourceFile);
    return _restoreService.restoreSnapshot(
      db,
      snapshot,
      mode: mode,
      bookDecisions: bookDecisions,
    );
  }

  /// Creates and uploads a versioned .rsbk snapshot to Google Drive appDataFolder,
  /// and automatically trims backups to the latest 5 snapshots.
  Future<BackupOperationResult> createAndUploadRsbkBackup({
    required AppDatabase db,
  }) async {
    try {
      var account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();

      if (account == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Google Sign-In required for cloud sync.',
        );
      }

      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Failed to acquire authenticated Drive client.',
        );
      }

      final driveApi = drive.DriveApi(authClient);
      await db.checkpointWal();

      // Serialize to Gzipped bytes
      final bytes = await _serializer.serializeDatabase(db);
      final filename =
          'readsanctuary_snapshot_${DateTime.now().millisecondsSinceEpoch}.rsbk';

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(p.join(tempDir.path, filename));
      await tempFile.writeAsBytes(bytes);

      final uploadMedia = drive.Media(
        tempFile.openRead(),
        bytes.length,
      );

      final driveFile = drive.File(
        name: filename,
        parents: ['appDataFolder'],
      );

      await driveApi.files.create(
        driveFile,
        uploadMedia: uploadMedia,
      );

      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      // Enforce rolling retention limit (keep newest 5, delete older)
      await _trimRollingSnapshots(driveApi);

      return const BackupOperationResult(
        success: true,
        message: 'Versioned .rsbk snapshot uploaded to Google Drive.',
      );
    } catch (e) {
      return BackupOperationResult(
        success: false,
        message: 'Backup failed: $e',
      );
    }
  }

  /// Downloads and decodes the most recent .rsbk snapshot from Google Drive without restoring yet.
  Future<({BackupSnapshotDto? snapshot, String message})>
      downloadLatestRsbkSnapshot() async {
    try {
      var account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();

      if (account == null) {
        return (
          snapshot: null,
          message: 'Google Sign-In required to restore backup.',
        );
      }

      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        return (
          snapshot: null,
          message: 'Failed to acquire authenticated Drive client.',
        );
      }

      final driveApi = drive.DriveApi(authClient);

      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name contains 'readsanctuary_snapshot_' and trashed = false",
        orderBy: 'createdTime desc',
        $fields: 'files(id, name, createdTime)',
      );

      if (fileList.files == null || fileList.files!.isEmpty) {
        return (
          snapshot: null,
          message: 'No .rsbk snapshots found in Google Drive AppData.',
        );
      }

      final latestFile = fileList.files!.first;
      final fileId = latestFile.id!;

      final media = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final byteChunks = <int>[];
      await for (final chunk in media.stream) {
        byteChunks.addAll(chunk);
      }

      final snapshot = await _deserializer.deserializeBytes(byteChunks);
      return (snapshot: snapshot, message: 'Snapshot ready.');
    } catch (e) {
      return (snapshot: null, message: 'Restore failed: $e');
    }
  }

  /// Downloads and smart-merges the most recent .rsbk snapshot from Google Drive.
  Future<BackupOperationResult> downloadAndRestoreLatestRsbk({
    required AppDatabase db,
    RestoreMode mode = RestoreMode.smartMerge,
    Map<String, ConflictResolution>? bookDecisions,
  }) async {
    try {
      final downloaded = await downloadLatestRsbkSnapshot();
      final snapshot = downloaded.snapshot;
      if (snapshot == null) {
        return BackupOperationResult(
          success: false,
          message: downloaded.message,
        );
      }

      final result = await _restoreService.restoreSnapshot(
        db,
        snapshot,
        mode: mode,
        bookDecisions: bookDecisions,
      );

      return BackupOperationResult(
        success: true,
        message:
            'Snapshot restored: ${result.booksMerged} books merged idempotently.',
        restoreResult: result,
      );
    } catch (e) {
      return BackupOperationResult(
        success: false,
        message: 'Restore failed: $e',
      );
    }
  }

  /// Trims cloud backups in appDataFolder to keep only the newest [maxRollingSnapshots].
  Future<void> _trimRollingSnapshots(drive.DriveApi driveApi) async {
    try {
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name contains 'readsanctuary_snapshot_' and trashed = false",
        orderBy: 'createdTime desc',
        $fields: 'files(id, name, createdTime)',
      );

      final files = fileList.files ?? [];
      if (files.length > maxRollingSnapshots) {
        for (int i = maxRollingSnapshots; i < files.length; i++) {
          final oldId = files[i].id;
          if (oldId != null) {
            await driveApi.files.delete(oldId);
          }
        }
      }
    } catch (_) {}
  }

  /// Creates and uploads a full backup archive to Google Drive appDataFolder.
  /// Flushes SQLite WAL first so that app_database.sqlite is 100% current.
  Future<BackupOperationResult> createAndUploadBackup({
    required AppDatabase db,
  }) async {
    try {
      var account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();

      if (account == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Google Sign-In required for cloud sync.',
        );
      }

      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Failed to acquire authenticated Drive client.',
        );
      }

      final driveApi = drive.DriveApi(authClient);

      // 2. Flush SQLite WAL so all data is in app_database.sqlite
      await db.checkpointWal();

      // 3. Locate database and media folder
      final appDocs = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(appDocs.path, 'app_database.sqlite'));
      final mediaDir = Directory(p.join(appDocs.path, 'media'));

      final allBooks = await db.bookDao.getAllBooks();

      // 4. Create ZIP archive in temporary directory
      final tempDir = await getTemporaryDirectory();
      final zipFile = File(p.join(tempDir.path, backupFileName));

      await _archiveService.createBackupArchive(
        dbFile: dbFile,
        mediaDir: mediaDir,
        outputZipFile: zipFile,
        bookCount: allBooks.length,
      );

      // 5. Query existing backup file in Google Drive AppData folder
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = '$backupFileName' and trashed = false",
        $fields: 'files(id, name)',
      );

      final uploadMedia = drive.Media(
        zipFile.openRead(),
        await zipFile.length(),
      );

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        final existingId = fileList.files!.first.id!;
        await driveApi.files.update(
          drive.File(),
          existingId,
          uploadMedia: uploadMedia,
        );
      } else {
        final driveFile = drive.File(
          name: backupFileName,
          parents: ['appDataFolder'],
        );
        await driveApi.files.create(
          driveFile,
          uploadMedia: uploadMedia,
        );
      }

      if (await zipFile.exists()) {
        await zipFile.delete();
      }

      return const BackupOperationResult(
        success: true,
        message: 'Cloud backup uploaded successfully to Google Drive.',
      );
    } catch (e) {
      return BackupOperationResult(
        success: false,
        message: 'Backup failed: $e',
      );
    }
  }

  /// Downloads and restores the latest backup from Google Drive appDataFolder.
  Future<BackupOperationResult> downloadAndRestoreBackup({
    required WidgetRef ref,
  }) async {
    try {
      var account = _googleSignIn.currentUser;
      account ??= await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();

      if (account == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Google Sign-In required to restore backup.',
        );
      }

      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        return const BackupOperationResult(
          success: false,
          message: 'Failed to acquire authenticated Drive client.',
        );
      }

      final driveApi = drive.DriveApi(authClient);

      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = '$backupFileName' and trashed = false",
        $fields: 'files(id, name)',
      );

      if (fileList.files == null || fileList.files!.isEmpty) {
        return const BackupOperationResult(
          success: false,
          message: 'No backup found in Google Drive AppData folder.',
        );
      }

      final fileId = fileList.files!.first.id!;

      final tempDir = await getTemporaryDirectory();
      final tempZip = File(p.join(tempDir.path, 'downloaded_$backupFileName'));

      final media = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final sink = tempZip.openWrite();
      await media.stream.pipe(sink);

      ref.invalidate(appDatabaseProvider);

      final appDocs = await getApplicationDocumentsDirectory();
      final manifest = await _archiveService.restoreBackupArchive(
        backupZipFile: tempZip,
        targetDirectory: appDocs,
      );

      if (await tempZip.exists()) {
        await tempZip.delete();
      }

      ref.invalidate(appDatabaseProvider);

      return BackupOperationResult(
        success: true,
        message: 'Library restored successfully (${manifest.bookCount} books).',
        manifest: manifest,
      );
    } catch (e) {
      return BackupOperationResult(
        success: false,
        message: 'Restore failed: $e',
      );
    }
  }

  /// 100% Free Local Backup Export (Anti-Lock-In Promise)
  Future<File> exportLocalBackup({
    required AppDatabase db,
    required File targetFile,
  }) async {
    await db.checkpointWal();
    final appDocs = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(appDocs.path, 'app_database.sqlite'));
    final mediaDir = Directory(p.join(appDocs.path, 'media'));
    final allBooks = await db.bookDao.getAllBooks();

    return _archiveService.createBackupArchive(
      dbFile: dbFile,
      mediaDir: mediaDir,
      outputZipFile: targetFile,
      bookCount: allBooks.length,
    );
  }

  /// 100% Free Local Backup Restore (Anti-Lock-In Promise)
  Future<BackupManifest> importLocalBackup({
    required File sourceZipFile,
    required WidgetRef ref,
  }) async {
    ref.invalidate(appDatabaseProvider);
    final appDocs = await getApplicationDocumentsDirectory();
    final manifest = await _archiveService.restoreBackupArchive(
      backupZipFile: sourceZipFile,
      targetDirectory: appDocs,
    );
    ref.invalidate(appDatabaseProvider);
    return manifest;
  }
}

final googleDriveBackupServiceProvider =
    Provider<GoogleDriveBackupService>((ref) {
  return GoogleDriveBackupService();
});
