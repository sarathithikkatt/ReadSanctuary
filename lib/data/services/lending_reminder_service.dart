import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../local/database.dart';
import 'diagnostic_log_service.dart';

/// Schedules and cancels local notifications for lent-out books.
class LendingReminderService {
  static const String channelId = 'lending_reminders';
  static const String channelName = 'Book Lending Reminders';
  static const String channelDescription =
      'Reminders when a lent-out book is due back.';

  final FlutterLocalNotificationsPlugin _plugin;
  final tz.Location? _locationOverride;
  final DiagnosticLogService? _logger;
  bool _initialized = false;

  LendingReminderService({
    FlutterLocalNotificationsPlugin? plugin,
    tz.Location? location,
    DiagnosticLogService? logger,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _locationOverride = location,
        _logger = logger;

  /// Deterministic positive 31-bit notification ID derived from [bookId].
  static int notificationIdForBook(String bookId) {
    int hash = 0x811c9dc5;
    for (final unit in bookId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash & 0x7FFFFFFF;
  }

  /// Computes the reminder [DateTime] for a lent book (`lentAt + remindAfterDays`).
  static DateTime? computeReminderDate(Book book) {
    if (book.lentAt == null ||
        book.remindAfterDays == null ||
        book.remindAfterDays! <= 0) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(book.lentAt!)
        .add(Duration(days: book.remindAfterDays!));
  }

  /// Initializes timezone database and local notification plugin.
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
    } catch (_) {}

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxSettings =
        LinuxInitializationSettings(defaultActionName: 'Open ReadSanctuary');
    const windowsSettings = WindowsInitializationSettings(
      appName: 'ReadSanctuary',
      appUserModelId: 'com.readsanctuary.readsanctuary',
      guid: '8b5c6e40-2d1b-4c6e-9b7a-0f1d2e3a4b5c',
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
      windows: windowsSettings,
    );

    try {
      await _plugin.initialize(initSettings);
    } catch (e, st) {
      _logger?.warning(
        'LendingReminderService',
        'Failed initializing local notifications plugin',
        error: e,
        stackTrace: st,
      );
    }
    _initialized = true;
  }

  tz.Location _resolveLocation() {
    final override = _locationOverride;
    if (override != null) return override;
    try {
      tz_data.initializeTimeZones();
    } catch (_) {}
    return tz.local;
  }

  /// Synchronizes the scheduled notification for [book]:
  /// - Schedules at `lentAt + remindAfterDays` when `status == 'lent'` and valid.
  /// - Cancels any pending notification otherwise.
  Future<void> syncForBook(Book book) async {
    final notificationId = notificationIdForBook(book.id);
    final reminderDate = computeReminderDate(book);

    if (book.status != 'lent' ||
        book.deletedAt != null ||
        reminderDate == null) {
      await cancelReminder(book.id);
      return;
    }

    final location = _resolveLocation();
    final scheduledDate = tz.TZDateTime.from(reminderDate, location);
    final borrower = (book.subtitle != null && book.subtitle!.trim().isNotEmpty)
        ? book.subtitle!.trim()
        : 'your friend';

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      notificationId,
      'Book Return Reminder: ${book.title}',
      'Check in with $borrower — "${book.title}" was lent ${book.remindAfterDays} days ago.',
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: book.id,
    );
  }

  /// Cancels any scheduled lending reminder for [bookId].
  Future<void> cancelReminder(String bookId) async {
    await _plugin.cancel(notificationIdForBook(bookId));
  }
}

final lendingReminderServiceProvider = Provider<LendingReminderService>((ref) {
  return LendingReminderService(
    logger: ref.watch(diagnosticLogServiceProvider),
  );
});
