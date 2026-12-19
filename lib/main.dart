import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/utils/image_storage_helper.dart';
import 'data/services/diagnostic_log_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final logger = DiagnosticLogService.instance;
  installGlobalErrorHandlers(logger);

  try {
    await ImageStorageHelper().getMediaDirectory();
  } catch (e, st) {
    await logger.warning(
      'AppBootstrap',
      'Failed preparing media directory',
      error: e,
      stackTrace: st,
    );
  }

  await logger.info('AppBootstrap', 'ReadSanctuary started');

  runApp(
    const ProviderScope(
      child: ReadSanctuaryApp(),
    ),
  );
}
