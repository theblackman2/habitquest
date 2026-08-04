import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitquest/core/database/app_database.dart';
import 'package:habitquest/core/database/reference_data_seeder.dart';
import 'package:habitquest/core/logging/app_logger.dart';
import 'package:habitquest/core/time/app_clock.dart';

void main() {
  late AppDatabase database;
  late ReferenceDataSeeder seeder;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    seeder = ReferenceDataSeeder(
      database: database,
      clock: FixedAppClock(DateTime.utc(2026, 8, 4, 10)),
      logger: const NoopAppLogger(),
    );
  });

  tearDown(() => database.close());

  test('seeds localized categories and achievements idempotently', () async {
    await seeder.seed();
    await seeder.seed();

    final categories = await database.select(database.categories).get();
    final achievements = await database.select(database.achievements).get();
    final version = await (database.select(
      database.applicationSettings,
    )..where((row) => row.key.equals('reference_data_version'))).getSingle();

    expect(categories, hasLength(10));
    expect(categories.every((category) => category.isSystem), isTrue);
    expect(
      categories.map((category) => category.nameKey),
      contains('categoryHealth'),
    );
    expect(achievements, hasLength(6));
    expect(
      achievements.map((item) => item.id),
      contains('achievement.first_step'),
    );
    expect(version.value, '${ReferenceDataSeeder.currentVersion}');
    expect(version.updatedAt.toUtc(), DateTime.utc(2026, 8, 4, 10));
  });
}
