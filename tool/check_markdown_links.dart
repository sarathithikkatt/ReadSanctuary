import 'dart:io';

/// Verifies all relative file/image paths and `#anchor` links inside root Markdown documentation files.
Future<void> main() async {
  final files = [
    File('README.md'),
    File('README_DEV.md'),
    File('ROADMAP.md'),
    File('requirement.md'),
    File('plan.md'),
  ];
  final errors = <String>[];

  for (final file in files) {
    if (!await file.exists()) {
      errors.add('Missing markdown file: ${file.path}');
      continue;
    }

    final content = await file.readAsString();
    final anchors = _extractGitHubAnchors(content);
    final linkPattern = RegExp(r'!?\[[^\]]*\]\(([^)]+)\)');

    for (final match in linkPattern.allMatches(content)) {
      final rawTarget = match.group(1)?.trim() ?? '';
      if (rawTarget.isEmpty ||
          rawTarget.startsWith('http://') ||
          rawTarget.startsWith('https://') ||
          rawTarget.startsWith('mailto:')) {
        continue;
      }

      if (rawTarget.startsWith('#')) {
        final anchor = rawTarget.substring(1);
        if (!anchors.contains(anchor)) {
          errors.add('${file.path}: broken anchor link "$rawTarget"');
        }
        continue;
      }

      final hashIdx = rawTarget.indexOf('#');
      final pathPart =
          hashIdx == -1 ? rawTarget : rawTarget.substring(0, hashIdx);
      final anchorPart =
          hashIdx == -1 ? null : rawTarget.substring(hashIdx + 1);

      final targetEntity = FileSystemEntity.typeSync(pathPart);
      if (targetEntity == FileSystemEntityType.notFound) {
        errors.add('${file.path}: missing relative target "$pathPart"');
        continue;
      }

      if (anchorPart != null &&
          anchorPart.isNotEmpty &&
          pathPart.endsWith('.md')) {
        final targetAnchors =
            _extractGitHubAnchors(await File(pathPart).readAsString());
        if (!targetAnchors.contains(anchorPart)) {
          errors.add('${file.path}: broken cross-file anchor "$rawTarget"');
        }
      }
    }
  }

  if (errors.isNotEmpty) {
    for (final e in errors) {
      stderr.writeln('ERROR: $e');
    }
    exitCode = 1;
  } else {
    stdout.writeln(
        'All Markdown relative paths and anchor links resolved cleanly.');
  }
}

Set<String> _extractGitHubAnchors(String markdown) {
  final anchors = <String>{};
  final counts = <String, int>{};
  final headingPattern = RegExp(r'^#{1,6}\s+(.+)$', multiLine: true);

  for (final match in headingPattern.allMatches(markdown)) {
    final rawTitle = match.group(1)!.trim();
    var slug = rawTitle
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '-');
    if (counts.containsKey(slug)) {
      final next = counts[slug]! + 1;
      counts[slug] = next;
      slug = '$slug-$next';
    } else {
      counts[slug] = 0;
    }
    anchors.add(slug);
  }
  return anchors;
}
