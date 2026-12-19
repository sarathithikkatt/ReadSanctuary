import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/services/lending_reminder_service.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class MockFlutterLocalNotificationsPlugin extends Mock
    implements FlutterLocalNotificationsPlugin {}

void main() {
  late MockFlutterLocalNotificationsPlugin mockPlugin;
  late LendingReminderService service;

  setUpAll(() {
    tz_data.initializeTimeZones();
    registerFallbackValue(tz.TZDateTime.now(tz.UTC));
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(AndroidScheduleMode.inexactAllowWhileIdle);
  });

  setUp(() {
    mockPlugin = MockFlutterLocalNotificationsPlugin();
    service = LendingReminderService(
      plugin: mockPlugin,
      location: tz.UTC,
    );

    when(
      () => mockPlugin.zonedSchedule(
        any(),
        any(),
        any(),
        any(),
        any(),
        androidScheduleMode: any(named: 'androidScheduleMode'),
        payload: any(named: 'payload'),
        matchDateTimeComponents: any(named: 'matchDateTimeComponents'),
      ),
    ).thenAnswer((_) async {});

    when(() => mockPlugin.cancel(any(), tag: any(named: 'tag')))
        .thenAnswer((_) async {});
  });

  test(
      'schedules exact lentAt + remindAfterDays notification when status becomes lent and cancels on return or deletion',
      () async {
    final lentAt = DateTime.utc(2027, 1, 10, 9, 0).millisecondsSinceEpoch;
    const remindDays = 14;
    final expectedDate = tz.TZDateTime.from(
      DateTime.fromMillisecondsSinceEpoch(lentAt)
          .add(const Duration(days: remindDays)),
      tz.UTC,
    );
    final expectedId =
        LendingReminderService.notificationIdForBook('book-lend-1');

    final lentBook = Book(
      id: 'book-lend-1',
      title: 'Piranesi',
      subtitle: 'Alex',
      authors: '["Susanna Clarke"]',
      pageCount: 245,
      format: 'hardcover',
      status: 'lent',
      lentAt: lentAt,
      remindAfterDays: remindDays,
      lastReadPage: 1,
      spineColorHex: 0xFF123456,
      spineTextHex: 0xFFFFFFFF,
      createdAt: lentAt,
      updatedAt: lentAt,
    );

    await service.syncForBook(lentBook);

    verify(
      () => mockPlugin.zonedSchedule(
        expectedId,
        any(that: contains('Piranesi')),
        any(that: contains('Alex')),
        expectedDate,
        any(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'book-lend-1',
      ),
    ).called(1);

    // Status changes to finished (returned) -> cancels reminder
    final returnedBook = lentBook.copyWith(status: 'finished');
    await service.syncForBook(returnedBook);
    verify(() => mockPlugin.cancel(expectedId)).called(1);

    // Deletion also cancels reminder
    await service.cancelReminder('book-lend-1');
    verify(() => mockPlugin.cancel(expectedId)).called(1);
  });
}
