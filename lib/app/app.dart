import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/chuvash_tokens.dart';
import 'theme/appearance.dart';

class ChuvashApp extends ConsumerStatefulWidget {
  const ChuvashApp({super.key});

  @override
  ConsumerState<ChuvashApp> createState() => _ChuvashAppState();
}

class _ChuvashAppState extends ConsumerState<ChuvashApp> {
  late final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(appearanceProvider);
    return DynamicColorBuilder(
      builder: (light, dark) => MaterialApp.router(
        title: 'Чӑваш чӗлхи',
        debugShowCheckedModeBanner: false,
        theme: buildChuvashTheme(light, Brightness.light),
        darkTheme: buildChuvashTheme(dark, Brightness.dark),
        themeMode: mode,
        routerConfig: _router,
      ),
    );
  }
}
