import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/seed/chuvash_normalizer.dart';
import '../../../core/database/seed/lemma.dart';

class DictionaryHit {
  const DictionaryHit({
    required this.lemmaCv,
    required this.translationRu,
    this.exampleCv,
    this.note,
  });

  final String lemmaCv;
  final String translationRu;
  final String? exampleCv;
  final String? note;
}

class DictionaryRepository {
  DictionaryRepository(this._db);

  final AppDatabase _db;

  Future<int> count() => _db.dictionaryEntries.count().getSingle();

  Future<void> bookmark(String word, bool enabled) async {
    final lemma = dictionaryLemma(word);
    final exact = (await search(lemma))
        .where((h) => h.lemmaCv.toLowerCase() == lemma.toLowerCase())
        .firstOrNull;
    if (exact == null) return;
    final key = 'vocab:${exact.lemmaCv}';
    if (enabled) {
      await _db.setMeta(key, '1');
    } else {
      await _db.deleteMeta(key);
    }
  }

  Future<List<DictionaryHit>> saved() => _db
      .customSelect(
        "SELECT d.* FROM dictionary_entries d JOIN app_meta m ON m.key = 'vocab:' || d.lemma_cv "
        "WHERE m.value = '1' ORDER BY d.lemma_cv",
        readsFrom: {_db.appMeta, _db.dictionaryEntries},
      )
      .get()
      .then(
        (rows) => [
          for (final row in rows)
            DictionaryHit(
              lemmaCv: row.read<String>('lemma_cv'),
              translationRu: row.read<String>('translation_ru'),
              exampleCv: row.readNullable<String>('example_cv'),
              note: row.readNullable<String>('part_of_speech'),
            ),
        ],
      );

  Future<List<DictionaryHit>> listAll({int limit = 100}) async {
    final rows =
        await (_db.select(_db.dictionaryEntries)
              ..orderBy([(d) => OrderingTerm.asc(d.lemmaCv)])
              ..limit(limit))
            .get();
    return [
      for (final r in rows)
        DictionaryHit(
          lemmaCv: r.lemmaCv,
          translationRu: r.translationRu,
          exampleCv: r.exampleCv,
          note: r.partOfSpeech,
        ),
    ];
  }

  Future<List<DictionaryHit>> search(String query) async {
    final normalized = dictionaryLemma(query);
    if (normalized.isEmpty) return const [];
    final ftsRows = await _db.searchDictionaryFts(normalized);
    if (ftsRows.isNotEmpty) {
      return [
        for (final row in ftsRows)
          DictionaryHit(
            lemmaCv: (row['lemma_cv'] as String?) ?? '',
            note: row['part_of_speech'] as String?,
            translationRu: (row['translation_ru'] as String?) ?? '',
            exampleCv: (row['example_cv'] as String?)?.isEmpty ?? true
                ? null
                : row['example_cv'] as String?,
          ),
      ];
    }

    // Fallback substring match on dictionary_entries when FTS5 tokenization
    // yields no prefix hit.
    final tokens = RegExp(
      r'[\p{L}\p{N}]+',
      unicode: true,
    ).allMatches(normalized).map((m) => m.group(0)!.toLowerCase()).toList();
    if (tokens.isEmpty) return const [];
    if (tokens.length != 1 || tokens.single.length < 3) return const [];
    final needle = tokens.single;
    final all = await _db.select(_db.dictionaryEntries).get();
    return [
      for (final r in all)
        if (r.lemmaCv.toLowerCase().contains(needle) ||
            r.translationRu.toLowerCase().contains(needle))
          DictionaryHit(
            lemmaCv: r.lemmaCv,
            translationRu: r.translationRu,
            exampleCv: r.exampleCv,
            note: r.partOfSpeech,
          ),
    ].take(20).toList();
  }

  Future<List<DictionaryHit>> lookupWord(String rawToken) {
    final cleaned = normalizeChuvash(rawToken)
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s-]+', unicode: true), ' ')
        .trim();
    if (cleaned.isEmpty) return Future.value(const []);
    return search(cleaned);
  }
}
