import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/services/google_drive_backup_service.dart';

void main() {
  group('GoogleDriveBackupService.computeMediaSyncPlan Tests', () {
    test(
        'detects missing local files for download, hash-mismatched remote files for upload, and honors includeEbooks',
        () {
      const local = MediaManifest(
        entries: {
          'covers/unchanged.jpg': MediaManifestEntry(
            relativePath: 'covers/unchanged.jpg',
            sha256: 'hash_same',
          ),
          'covers/edited_local.jpg': MediaManifestEntry(
            relativePath: 'covers/edited_local.jpg',
            sha256: 'hash_new_local',
          ),
          'spines/brand_new.jpg': MediaManifestEntry(
            relativePath: 'spines/brand_new.jpg',
            sha256: 'hash_new_spine',
          ),
          'pdfs/local_book.epub': MediaManifestEntry(
            relativePath: 'pdfs/local_book.epub',
            sha256: 'hash_epub_1',
          ),
        },
      );

      const remote = MediaManifest(
        entries: {
          'covers/unchanged.jpg': MediaManifestEntry(
            relativePath: 'covers/unchanged.jpg',
            sha256: 'hash_same',
          ),
          'covers/edited_local.jpg': MediaManifestEntry(
            relativePath: 'covers/edited_local.jpg',
            sha256: 'hash_stale_remote',
          ),
          'covers/missing_locally.jpg': MediaManifestEntry(
            relativePath: 'covers/missing_locally.jpg',
            sha256: 'hash_remote_only',
          ),
          'pdfs/remote_book.pdf': MediaManifestEntry(
            relativePath: 'pdfs/remote_book.pdf',
            sha256: 'hash_pdf_2',
          ),
        },
      );

      // 1. With includeEbooks: false
      final planNoEbooks = GoogleDriveBackupService.computeMediaSyncPlan(
        localManifest: local,
        remoteManifest: remote,
        includeEbooks: false,
      );

      expect(
        planNoEbooks.toUpload,
        equals(['covers/edited_local.jpg', 'spines/brand_new.jpg']),
      );
      expect(planNoEbooks.toDownload, equals(['covers/missing_locally.jpg']));
      expect(planNoEbooks.unchanged, equals(['covers/unchanged.jpg']));
      expect(
        planNoEbooks.skippedEbooks,
        equals(['pdfs/local_book.epub', 'pdfs/remote_book.pdf']),
      );

      // 2. With includeEbooks: true
      final planWithEbooks = GoogleDriveBackupService.computeMediaSyncPlan(
        localManifest: local,
        remoteManifest: remote,
        includeEbooks: true,
      );

      expect(
        planWithEbooks.toUpload,
        equals([
          'covers/edited_local.jpg',
          'pdfs/local_book.epub',
          'spines/brand_new.jpg',
        ]),
      );
      expect(
        planWithEbooks.toDownload,
        equals(['covers/missing_locally.jpg', 'pdfs/remote_book.pdf']),
      );
      expect(planWithEbooks.skippedEbooks, isEmpty);
    });
  });
}
