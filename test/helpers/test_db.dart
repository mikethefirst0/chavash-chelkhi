import 'package:chuvash_chelkhe/core/database/app_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fresh in-memory database with the bundled seed content.
///
/// Closed automatically at the end of the test.
Future<AppDatabase> openSeededTestDb() async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureSeeded();
  return db;
}

/// Noon UTC keeps the local calendar day stable for UTC-11…UTC+11.
DateTime noonUtc(int year, int month, int day, {int minutes = 0}) =>
    DateTime.utc(year, month, day, 12, minutes);
