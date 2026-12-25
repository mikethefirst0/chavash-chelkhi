import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/theme/appearance.dart';
import 'core/database/connection.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = openAppDatabase();
  try {
    await syncBundledSeedIfNeeded(db);
  } catch (e) {
    debugPrint('Seed sync skipped: $e');
  }
  // No-op when the bundled seed asset was copied or synced; fills fallback otherwise.
  await db.ensureSeeded();
  final mode = decodeTheme(await db.getMeta(appearanceKey));
  runApp(
    ProviderScope(
      overrides: [
        initialThemeProvider.overrideWithValue(mode),
        appDatabaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
      ],
      child: const ChuvashApp(),
    ),
  );
}
