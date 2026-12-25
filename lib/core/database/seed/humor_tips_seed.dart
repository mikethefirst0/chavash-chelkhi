/// Seed data for periodic self-ironic Russian learning tips (`HumorTips`).
///
/// Tone guardrail: warm, concise, ironic toward procrastination and the
/// interface itself — never mocking learner mistakes. Any Chuvash words are
/// taken verbatim from `docs/Chuv.md` in canonical Cyrillic (`ӑ ӗ ӳ ҫ`).
library;

class HumorTipSeed {
  const HumorTipSeed({
    required this.category,
    required this.jokeText,
    required this.techniqueTag,
  });

  final String category;
  final String jokeText;
  final String techniqueTag;
}

const List<HumorTipSeed> kHumorTipsSeed = [
  HumorTipSeed(
    category: 'spacing',
    jokeText:
        'Мозг как кот: если гладить каждые 5 секунд — сбежит. '
        'Повторяй с интервалами. Приложение подскажет, когда пора.',
    techniqueTag: 'spaced_repetition',
  ),
  HumorTipSeed(
    category: 'sleep',
    jokeText:
        'Лучший репетитор работает бесплатно и по ночам — это сон. '
        'Одна карточка перед сном, и он займётся остальным.',
    techniqueTag: 'sleep_consolidation',
  ),
  HumorTipSeed(
    category: 'speaking',
    jokeText:
        'Соседи думают, что ты разговариваешь со столом. '
        'Так и есть: «Ку сӗтел». Произноси вслух!',
    techniqueTag: 'speak_aloud',
  ),
  HumorTipSeed(
    category: 'habit',
    jokeText:
        'Правило двух минут: открыть приложение и сделать одну карточку. '
        'Тюлени тоже начинали с малого.',
    techniqueTag: 'two_minute_rule',
  ),
  HumorTipSeed(
    category: 'micro_habit',
    jokeText:
        'Цель в 1 карточку придумана для дней, когда сила воли ушла в отпуск. '
        'Сделал «Ку кӗнеке» — и уже молодец.',
    techniqueTag: 'tiny_habits',
  ),
  HumorTipSeed(
    category: 'micro_habit',
    jokeText:
        'Режим тюленя не требует подвигов: достаточно перевернуть одну '
        'карточку, пока закипает чайник.',
    techniqueTag: 'anchor_habit',
  ),
  HumorTipSeed(
    category: 'rest',
    jokeText:
        'Усталость — не повод сжигать привычку. Жми «Я устал» и посмотри '
        'одну лёгкую карточку без угрызений совести.',
    techniqueTag: 'zero_guilt',
  ),
  HumorTipSeed(
    category: 'rest',
    jokeText:
        'Заморозка хуплу существует потому, что жизнь длиннее любого стрика. '
        'Вернёшься завтра — всё на месте.',
    techniqueTag: 'streak_freeze',
  ),
  HumorTipSeed(
    category: 'recall',
    jokeText:
        'Подсматривать в ключ не стыдно, но 3 секунды честного вспоминания '
        'перед нажатием дают памяти втрое больше толку.',
    techniqueTag: 'active_recall',
  ),
  HumorTipSeed(
    category: 'recall',
    jokeText:
        'Если кнопка «Мозг вышел погулять» нажата честно — это не провал, '
        'а точная настройка расписания.',
    techniqueTag: 'honest_grading',
  ),
  HumorTipSeed(
    category: 'speaking',
    jokeText:
        'Мысленное чтение учит глаза, а не язык. Шепни «Эпӗ киле каятӑп» '
        'вслух — артикуляция запоминает быстрее.',
    techniqueTag: 'motor_memory',
  ),
  HumorTipSeed(
    category: 'speaking',
    jokeText:
        'Наращивай фразу с конца: «каятӑп» → «киле каятӑп» → «Эпӗ киле каятӑп». '
        'Мозгу проще собирать хвост, чем прыгать в середину.',
    techniqueTag: 'snowball_rtl',
  ),
  HumorTipSeed(
    category: 'harmony',
    jokeText:
        'Тёплые и хвойные гласные в карточках — не для красоты: глаза сами '
        'привыкнут отличать твёрдый ряд от мягкого без зубрёжки правил.',
    techniqueTag: 'visual_harmony',
  ),
  HumorTipSeed(
    category: 'harmony',
    jokeText:
        'Учи пары целиком: «килте ↔ киле», «хулара ↔ хулана». '
        'Готовые связки в речи срабатывают быстрее таблиц.',
    techniqueTag: 'chunking',
  ),
  HumorTipSeed(
    category: 'interleaving',
    jokeText:
        'Перемешивай утверждение, вопрос и отрицание в одном подходе. '
        'Мозг не любит сюрпризы, но именно на них он и растёт.',
    techniqueTag: 'interleaving',
  ),
  HumorTipSeed(
    category: 'interleaving',
    jokeText:
        'Чередуй «Ку кӗнеке мар», «Манӑн кӗнеке ҫук» и «Эпӗ вуламастӑп» — '
        'так три разных «не» перестанут путаться в очереди.',
    techniqueTag: 'contrastive_practice',
  ),
  HumorTipSeed(
    category: 'diacritics',
    jokeText:
        'Буквы ӑ ӗ ӳ ҫ не кусаются, просто требуют чуть больше внимания, '
        'чем обычная «а». Быстрая панель внизу экрана всегда под рукой.',
    techniqueTag: 'orthography_focus',
  ),
  HumorTipSeed(
    category: 'diacritics',
    jokeText:
        'Промах в диакритике — всего лишь опечатка, а не повод расстраиваться. '
        'Главное, чтобы смысл и аффикс попали в цель.',
    techniqueTag: 'gentle_feedback',
  ),
  HumorTipSeed(
    category: 'spacing',
    jokeText:
        'Пять минут сегодня и пять минут завтра работают лучше, чем '
        'героический марафон в воскресенье вечером.',
    techniqueTag: 'distributed_practice',
  ),
  HumorTipSeed(
    category: 'spacing',
    jokeText:
        'Когда карточка кажется слишком лёгкой, жми «Легко» без стеснения: '
        'пусть освободит место для тех, что посложнее.',
    techniqueTag: 'fsrs_efficiency',
  ),
  HumorTipSeed(
    category: 'sleep',
    jokeText:
        'Если слово никак не вспоминается вечером — отложи до утра. '
        'Утренний мозг часто находит то, что вечерний потерял.',
    techniqueTag: 'incubation',
  ),
  HumorTipSeed(
    category: 'habit',
    jokeText:
        'Привяжи повторение к кофе, метро или лифту: знакомый триггер '
        'экономит энергию на уговоры себя.',
    techniqueTag: 'habit_stacking',
  ),
  HumorTipSeed(
    category: 'speaking',
    jokeText:
        'Смотри на стол и говори «Ку сӗтел» без перевода в голове. '
        'Прямая связь предмет → фраза ускоряет речь вдвое.',
    techniqueTag: 'direct_association',
  ),
  HumorTipSeed(
    category: 'habit',
    jokeText:
        'Приложение предлагает поднять цель только после 5 дней сверх минимума. '
        'Никакого давления — темп выбираешь ты.',
    techniqueTag: 'autonomy',
  ),
];
