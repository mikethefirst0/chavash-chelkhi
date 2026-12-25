import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';

const appearanceKey = 'ui.theme';
ThemeMode decodeTheme(String? value) =>
    ThemeMode.values.where((mode) => mode.name == value).firstOrNull ??
    ThemeMode.system;

final initialThemeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);
final appearanceProvider = NotifierProvider<Appearance, ThemeMode>(
  Appearance.new,
);

class Appearance extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(initialThemeProvider);

  Future<void> setMode(ThemeMode mode) async {
    await ref.read(appDatabaseProvider).setMeta(appearanceKey, mode.name);
    if (ref.mounted) state = mode;
  }

  Future<void> restore() async {
    final value = await ref.read(appDatabaseProvider).getMeta(appearanceKey);
    if (ref.mounted) state = decodeTheme(value);
  }
}

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Настройки',
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _AppearanceSheet(),
    ),
  );
}

class _AppearanceSheet extends ConsumerWidget {
  const _AppearanceSheet();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(appearanceProvider);
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Тема приложения', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 14),
            for (final (mode, name, icon) in const [
              (
                ThemeMode.system,
                'Как на устройстве',
                Icons.brightness_auto_outlined,
              ),
              (ThemeMode.light, 'Светлая', Icons.light_mode_outlined),
              (ThemeMode.dark, 'Тёмная', Icons.dark_mode_outlined),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: selected == mode
                      ? c.primaryContainer
                      : c.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    selected: mode == selected,
                    selectedColor: c.onPrimaryContainer,
                    leading: Icon(icon),
                    title: Text(name),
                    trailing: Icon(
                      selected == mode
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                    ),
                    onTap: () async {
                      if (selected == mode) return;
                      try {
                        await ref
                            .read(appearanceProvider.notifier)
                            .setMode(mode);
                      } on Object catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Не удалось сохранить тему.'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Готово'),
            ),
          ],
        ),
      ),
    );
  }
}
