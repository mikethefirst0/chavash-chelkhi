import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../dictionary/presentation/dictionary_screen.dart';
import 'translation_screen.dart';

class LessonReader extends StatefulWidget {
  const LessonReader({super.key, required this.id, required this.title});
  final int id;
  final String title;
  @override
  State<LessonReader> createState() => _LessonReaderState();
}

class _LessonReaderState extends State<LessonReader> {
  late final sections = rootBundle
      .loadString('assets/db/reader.json')
      .then(
        (s) => (jsonDecode(s)['${widget.id}'] as List)
            .cast<Map<String, dynamic>>(),
      );
  int size = 1;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder(
      future: sections,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Не удалось открыть конспект');
        final rows = snapshot.data;
        if (rows == null) return const LinearProgressIndicator();
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: ReadingSurface(
            title: widget.title,
            caption: 'КОНСПЕКТ',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Размер текста',
                    onPressed: () => setState(() => size = (size + 1) % 3),
                    icon: const Icon(Icons.format_size),
                  ),
                ),
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0) const Divider(height: 32),
                  Text(
                    row['title'] as String,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LookupWords(
                    row['text'] as String,
                    russian: true,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: [16.0, 18.0, 21.0][size],
                      height: 1.6,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
