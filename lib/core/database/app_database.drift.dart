// dart format width=80
// ignore_for_file: type=lint
part of 'app_database.dart';

class $LessonsTable extends Lessons with TableInfo<$LessonsTable, Lesson> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _moduleIndexMeta = const VerificationMeta(
    'moduleIndex',
  );
  @override
  late final GeneratedColumn<int> moduleIndex = GeneratedColumn<int>(
    'module_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nuancesJsonMeta = const VerificationMeta(
    'nuancesJson',
  );
  @override
  late final GeneratedColumn<String> nuancesJson = GeneratedColumn<String>(
    'nuances_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _grammarTextRuMeta = const VerificationMeta(
    'grammarTextRu',
  );
  @override
  late final GeneratedColumn<String> grammarTextRu = GeneratedColumn<String>(
    'grammar_text_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _grammarTextCvJsonMeta = const VerificationMeta(
    'grammarTextCvJson',
  );
  @override
  late final GeneratedColumn<String> grammarTextCvJson =
      GeneratedColumn<String>(
        'grammar_text_cv_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    moduleIndex,
    orderIndex,
    title,
    level,
    nuancesJson,
    grammarTextRu,
    grammarTextCvJson,
    isCompleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lesson> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('module_index')) {
      context.handle(
        _moduleIndexMeta,
        moduleIndex.isAcceptableOrUnknown(
          data['module_index']!,
          _moduleIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_moduleIndexMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('nuances_json')) {
      context.handle(
        _nuancesJsonMeta,
        nuancesJson.isAcceptableOrUnknown(
          data['nuances_json']!,
          _nuancesJsonMeta,
        ),
      );
    }
    if (data.containsKey('grammar_text_ru')) {
      context.handle(
        _grammarTextRuMeta,
        grammarTextRu.isAcceptableOrUnknown(
          data['grammar_text_ru']!,
          _grammarTextRuMeta,
        ),
      );
    }
    if (data.containsKey('grammar_text_cv_json')) {
      context.handle(
        _grammarTextCvJsonMeta,
        grammarTextCvJson.isAcceptableOrUnknown(
          data['grammar_text_cv_json']!,
          _grammarTextCvJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lesson map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lesson(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      moduleIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}module_index'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      nuancesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nuances_json'],
      )!,
      grammarTextRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grammar_text_ru'],
      )!,
      grammarTextCvJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grammar_text_cv_json'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
    );
  }

  @override
  $LessonsTable createAlias(String alias) {
    return $LessonsTable(attachedDatabase, alias);
  }
}

class Lesson extends DataClass implements Insertable<Lesson> {
  final int id;
  final int moduleIndex;
  final int orderIndex;
  final String title;
  final String level;

  /// JSON array of short Russian nuance strings (3–4 per lesson).
  final String nuancesJson;
  final String grammarTextRu;

  /// JSON array of Chuvash key lines matching [grammarTextRu] sentences.
  final String grammarTextCvJson;
  final bool isCompleted;
  const Lesson({
    required this.id,
    required this.moduleIndex,
    required this.orderIndex,
    required this.title,
    required this.level,
    required this.nuancesJson,
    required this.grammarTextRu,
    required this.grammarTextCvJson,
    required this.isCompleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['module_index'] = Variable<int>(moduleIndex);
    map['order_index'] = Variable<int>(orderIndex);
    map['title'] = Variable<String>(title);
    map['level'] = Variable<String>(level);
    map['nuances_json'] = Variable<String>(nuancesJson);
    map['grammar_text_ru'] = Variable<String>(grammarTextRu);
    map['grammar_text_cv_json'] = Variable<String>(grammarTextCvJson);
    map['is_completed'] = Variable<bool>(isCompleted);
    return map;
  }

  LessonsCompanion toCompanion(bool nullToAbsent) {
    return LessonsCompanion(
      id: Value(id),
      moduleIndex: Value(moduleIndex),
      orderIndex: Value(orderIndex),
      title: Value(title),
      level: Value(level),
      nuancesJson: Value(nuancesJson),
      grammarTextRu: Value(grammarTextRu),
      grammarTextCvJson: Value(grammarTextCvJson),
      isCompleted: Value(isCompleted),
    );
  }

  factory Lesson.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lesson(
      id: serializer.fromJson<int>(json['id']),
      moduleIndex: serializer.fromJson<int>(json['moduleIndex']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      title: serializer.fromJson<String>(json['title']),
      level: serializer.fromJson<String>(json['level']),
      nuancesJson: serializer.fromJson<String>(json['nuancesJson']),
      grammarTextRu: serializer.fromJson<String>(json['grammarTextRu']),
      grammarTextCvJson: serializer.fromJson<String>(json['grammarTextCvJson']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'moduleIndex': serializer.toJson<int>(moduleIndex),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'title': serializer.toJson<String>(title),
      'level': serializer.toJson<String>(level),
      'nuancesJson': serializer.toJson<String>(nuancesJson),
      'grammarTextRu': serializer.toJson<String>(grammarTextRu),
      'grammarTextCvJson': serializer.toJson<String>(grammarTextCvJson),
      'isCompleted': serializer.toJson<bool>(isCompleted),
    };
  }

  Lesson copyWith({
    int? id,
    int? moduleIndex,
    int? orderIndex,
    String? title,
    String? level,
    String? nuancesJson,
    String? grammarTextRu,
    String? grammarTextCvJson,
    bool? isCompleted,
  }) => Lesson(
    id: id ?? this.id,
    moduleIndex: moduleIndex ?? this.moduleIndex,
    orderIndex: orderIndex ?? this.orderIndex,
    title: title ?? this.title,
    level: level ?? this.level,
    nuancesJson: nuancesJson ?? this.nuancesJson,
    grammarTextRu: grammarTextRu ?? this.grammarTextRu,
    grammarTextCvJson: grammarTextCvJson ?? this.grammarTextCvJson,
    isCompleted: isCompleted ?? this.isCompleted,
  );
  Lesson copyWithCompanion(LessonsCompanion data) {
    return Lesson(
      id: data.id.present ? data.id.value : this.id,
      moduleIndex: data.moduleIndex.present
          ? data.moduleIndex.value
          : this.moduleIndex,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      title: data.title.present ? data.title.value : this.title,
      level: data.level.present ? data.level.value : this.level,
      nuancesJson: data.nuancesJson.present
          ? data.nuancesJson.value
          : this.nuancesJson,
      grammarTextRu: data.grammarTextRu.present
          ? data.grammarTextRu.value
          : this.grammarTextRu,
      grammarTextCvJson: data.grammarTextCvJson.present
          ? data.grammarTextCvJson.value
          : this.grammarTextCvJson,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lesson(')
          ..write('id: $id, ')
          ..write('moduleIndex: $moduleIndex, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('nuancesJson: $nuancesJson, ')
          ..write('grammarTextRu: $grammarTextRu, ')
          ..write('grammarTextCvJson: $grammarTextCvJson, ')
          ..write('isCompleted: $isCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    moduleIndex,
    orderIndex,
    title,
    level,
    nuancesJson,
    grammarTextRu,
    grammarTextCvJson,
    isCompleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lesson &&
          other.id == this.id &&
          other.moduleIndex == this.moduleIndex &&
          other.orderIndex == this.orderIndex &&
          other.title == this.title &&
          other.level == this.level &&
          other.nuancesJson == this.nuancesJson &&
          other.grammarTextRu == this.grammarTextRu &&
          other.grammarTextCvJson == this.grammarTextCvJson &&
          other.isCompleted == this.isCompleted);
}

class LessonsCompanion extends UpdateCompanion<Lesson> {
  final Value<int> id;
  final Value<int> moduleIndex;
  final Value<int> orderIndex;
  final Value<String> title;
  final Value<String> level;
  final Value<String> nuancesJson;
  final Value<String> grammarTextRu;
  final Value<String> grammarTextCvJson;
  final Value<bool> isCompleted;
  const LessonsCompanion({
    this.id = const Value.absent(),
    this.moduleIndex = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.title = const Value.absent(),
    this.level = const Value.absent(),
    this.nuancesJson = const Value.absent(),
    this.grammarTextRu = const Value.absent(),
    this.grammarTextCvJson = const Value.absent(),
    this.isCompleted = const Value.absent(),
  });
  LessonsCompanion.insert({
    this.id = const Value.absent(),
    required int moduleIndex,
    required int orderIndex,
    required String title,
    required String level,
    this.nuancesJson = const Value.absent(),
    this.grammarTextRu = const Value.absent(),
    this.grammarTextCvJson = const Value.absent(),
    this.isCompleted = const Value.absent(),
  }) : moduleIndex = Value(moduleIndex),
       orderIndex = Value(orderIndex),
       title = Value(title),
       level = Value(level);
  static Insertable<Lesson> custom({
    Expression<int>? id,
    Expression<int>? moduleIndex,
    Expression<int>? orderIndex,
    Expression<String>? title,
    Expression<String>? level,
    Expression<String>? nuancesJson,
    Expression<String>? grammarTextRu,
    Expression<String>? grammarTextCvJson,
    Expression<bool>? isCompleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (moduleIndex != null) 'module_index': moduleIndex,
      if (orderIndex != null) 'order_index': orderIndex,
      if (title != null) 'title': title,
      if (level != null) 'level': level,
      if (nuancesJson != null) 'nuances_json': nuancesJson,
      if (grammarTextRu != null) 'grammar_text_ru': grammarTextRu,
      if (grammarTextCvJson != null) 'grammar_text_cv_json': grammarTextCvJson,
      if (isCompleted != null) 'is_completed': isCompleted,
    });
  }

  LessonsCompanion copyWith({
    Value<int>? id,
    Value<int>? moduleIndex,
    Value<int>? orderIndex,
    Value<String>? title,
    Value<String>? level,
    Value<String>? nuancesJson,
    Value<String>? grammarTextRu,
    Value<String>? grammarTextCvJson,
    Value<bool>? isCompleted,
  }) {
    return LessonsCompanion(
      id: id ?? this.id,
      moduleIndex: moduleIndex ?? this.moduleIndex,
      orderIndex: orderIndex ?? this.orderIndex,
      title: title ?? this.title,
      level: level ?? this.level,
      nuancesJson: nuancesJson ?? this.nuancesJson,
      grammarTextRu: grammarTextRu ?? this.grammarTextRu,
      grammarTextCvJson: grammarTextCvJson ?? this.grammarTextCvJson,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (moduleIndex.present) {
      map['module_index'] = Variable<int>(moduleIndex.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (nuancesJson.present) {
      map['nuances_json'] = Variable<String>(nuancesJson.value);
    }
    if (grammarTextRu.present) {
      map['grammar_text_ru'] = Variable<String>(grammarTextRu.value);
    }
    if (grammarTextCvJson.present) {
      map['grammar_text_cv_json'] = Variable<String>(grammarTextCvJson.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonsCompanion(')
          ..write('id: $id, ')
          ..write('moduleIndex: $moduleIndex, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('nuancesJson: $nuancesJson, ')
          ..write('grammarTextRu: $grammarTextRu, ')
          ..write('grammarTextCvJson: $grammarTextCvJson, ')
          ..write('isCompleted: $isCompleted')
          ..write(')'))
        .toString();
  }
}

class $LessonPlfsTable extends LessonPlfs
    with TableInfo<$LessonPlfsTable, LessonPlf> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonPlfsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _situationRuMeta = const VerificationMeta(
    'situationRu',
  );
  @override
  late final GeneratedColumn<String> situationRu = GeneratedColumn<String>(
    'situation_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formulaRuMeta = const VerificationMeta(
    'formulaRu',
  );
  @override
  late final GeneratedColumn<String> formulaRu = GeneratedColumn<String>(
    'formula_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formulaCvMeta = const VerificationMeta(
    'formulaCv',
  );
  @override
  late final GeneratedColumn<String> formulaCv = GeneratedColumn<String>(
    'formula_cv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleCvMeta = const VerificationMeta(
    'exampleCv',
  );
  @override
  late final GeneratedColumn<String> exampleCv = GeneratedColumn<String>(
    'example_cv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleRuMeta = const VerificationMeta(
    'exampleRu',
  );
  @override
  late final GeneratedColumn<String> exampleRu = GeneratedColumn<String>(
    'example_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lessonId,
    situationRu,
    formulaRu,
    formulaCv,
    exampleCv,
    exampleRu,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_plfs';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonPlf> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('situation_ru')) {
      context.handle(
        _situationRuMeta,
        situationRu.isAcceptableOrUnknown(
          data['situation_ru']!,
          _situationRuMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_situationRuMeta);
    }
    if (data.containsKey('formula_ru')) {
      context.handle(
        _formulaRuMeta,
        formulaRu.isAcceptableOrUnknown(data['formula_ru']!, _formulaRuMeta),
      );
    } else if (isInserting) {
      context.missing(_formulaRuMeta);
    }
    if (data.containsKey('formula_cv')) {
      context.handle(
        _formulaCvMeta,
        formulaCv.isAcceptableOrUnknown(data['formula_cv']!, _formulaCvMeta),
      );
    } else if (isInserting) {
      context.missing(_formulaCvMeta);
    }
    if (data.containsKey('example_cv')) {
      context.handle(
        _exampleCvMeta,
        exampleCv.isAcceptableOrUnknown(data['example_cv']!, _exampleCvMeta),
      );
    } else if (isInserting) {
      context.missing(_exampleCvMeta);
    }
    if (data.containsKey('example_ru')) {
      context.handle(
        _exampleRuMeta,
        exampleRu.isAcceptableOrUnknown(data['example_ru']!, _exampleRuMeta),
      );
    } else if (isInserting) {
      context.missing(_exampleRuMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LessonPlf map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonPlf(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      situationRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}situation_ru'],
      )!,
      formulaRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}formula_ru'],
      )!,
      formulaCv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}formula_cv'],
      )!,
      exampleCv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_cv'],
      )!,
      exampleRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_ru'],
      )!,
    );
  }

  @override
  $LessonPlfsTable createAlias(String alias) {
    return $LessonPlfsTable(attachedDatabase, alias);
  }
}

class LessonPlf extends DataClass implements Insertable<LessonPlf> {
  final int id;
  final int lessonId;
  final String situationRu;
  final String formulaRu;
  final String formulaCv;
  final String exampleCv;
  final String exampleRu;
  const LessonPlf({
    required this.id,
    required this.lessonId,
    required this.situationRu,
    required this.formulaRu,
    required this.formulaCv,
    required this.exampleCv,
    required this.exampleRu,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lesson_id'] = Variable<int>(lessonId);
    map['situation_ru'] = Variable<String>(situationRu);
    map['formula_ru'] = Variable<String>(formulaRu);
    map['formula_cv'] = Variable<String>(formulaCv);
    map['example_cv'] = Variable<String>(exampleCv);
    map['example_ru'] = Variable<String>(exampleRu);
    return map;
  }

  LessonPlfsCompanion toCompanion(bool nullToAbsent) {
    return LessonPlfsCompanion(
      id: Value(id),
      lessonId: Value(lessonId),
      situationRu: Value(situationRu),
      formulaRu: Value(formulaRu),
      formulaCv: Value(formulaCv),
      exampleCv: Value(exampleCv),
      exampleRu: Value(exampleRu),
    );
  }

  factory LessonPlf.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonPlf(
      id: serializer.fromJson<int>(json['id']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      situationRu: serializer.fromJson<String>(json['situationRu']),
      formulaRu: serializer.fromJson<String>(json['formulaRu']),
      formulaCv: serializer.fromJson<String>(json['formulaCv']),
      exampleCv: serializer.fromJson<String>(json['exampleCv']),
      exampleRu: serializer.fromJson<String>(json['exampleRu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lessonId': serializer.toJson<int>(lessonId),
      'situationRu': serializer.toJson<String>(situationRu),
      'formulaRu': serializer.toJson<String>(formulaRu),
      'formulaCv': serializer.toJson<String>(formulaCv),
      'exampleCv': serializer.toJson<String>(exampleCv),
      'exampleRu': serializer.toJson<String>(exampleRu),
    };
  }

  LessonPlf copyWith({
    int? id,
    int? lessonId,
    String? situationRu,
    String? formulaRu,
    String? formulaCv,
    String? exampleCv,
    String? exampleRu,
  }) => LessonPlf(
    id: id ?? this.id,
    lessonId: lessonId ?? this.lessonId,
    situationRu: situationRu ?? this.situationRu,
    formulaRu: formulaRu ?? this.formulaRu,
    formulaCv: formulaCv ?? this.formulaCv,
    exampleCv: exampleCv ?? this.exampleCv,
    exampleRu: exampleRu ?? this.exampleRu,
  );
  LessonPlf copyWithCompanion(LessonPlfsCompanion data) {
    return LessonPlf(
      id: data.id.present ? data.id.value : this.id,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      situationRu: data.situationRu.present
          ? data.situationRu.value
          : this.situationRu,
      formulaRu: data.formulaRu.present ? data.formulaRu.value : this.formulaRu,
      formulaCv: data.formulaCv.present ? data.formulaCv.value : this.formulaCv,
      exampleCv: data.exampleCv.present ? data.exampleCv.value : this.exampleCv,
      exampleRu: data.exampleRu.present ? data.exampleRu.value : this.exampleRu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonPlf(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('situationRu: $situationRu, ')
          ..write('formulaRu: $formulaRu, ')
          ..write('formulaCv: $formulaCv, ')
          ..write('exampleCv: $exampleCv, ')
          ..write('exampleRu: $exampleRu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonId,
    situationRu,
    formulaRu,
    formulaCv,
    exampleCv,
    exampleRu,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonPlf &&
          other.id == this.id &&
          other.lessonId == this.lessonId &&
          other.situationRu == this.situationRu &&
          other.formulaRu == this.formulaRu &&
          other.formulaCv == this.formulaCv &&
          other.exampleCv == this.exampleCv &&
          other.exampleRu == this.exampleRu);
}

class LessonPlfsCompanion extends UpdateCompanion<LessonPlf> {
  final Value<int> id;
  final Value<int> lessonId;
  final Value<String> situationRu;
  final Value<String> formulaRu;
  final Value<String> formulaCv;
  final Value<String> exampleCv;
  final Value<String> exampleRu;
  const LessonPlfsCompanion({
    this.id = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.situationRu = const Value.absent(),
    this.formulaRu = const Value.absent(),
    this.formulaCv = const Value.absent(),
    this.exampleCv = const Value.absent(),
    this.exampleRu = const Value.absent(),
  });
  LessonPlfsCompanion.insert({
    this.id = const Value.absent(),
    required int lessonId,
    required String situationRu,
    required String formulaRu,
    required String formulaCv,
    required String exampleCv,
    required String exampleRu,
  }) : lessonId = Value(lessonId),
       situationRu = Value(situationRu),
       formulaRu = Value(formulaRu),
       formulaCv = Value(formulaCv),
       exampleCv = Value(exampleCv),
       exampleRu = Value(exampleRu);
  static Insertable<LessonPlf> custom({
    Expression<int>? id,
    Expression<int>? lessonId,
    Expression<String>? situationRu,
    Expression<String>? formulaRu,
    Expression<String>? formulaCv,
    Expression<String>? exampleCv,
    Expression<String>? exampleRu,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonId != null) 'lesson_id': lessonId,
      if (situationRu != null) 'situation_ru': situationRu,
      if (formulaRu != null) 'formula_ru': formulaRu,
      if (formulaCv != null) 'formula_cv': formulaCv,
      if (exampleCv != null) 'example_cv': exampleCv,
      if (exampleRu != null) 'example_ru': exampleRu,
    });
  }

  LessonPlfsCompanion copyWith({
    Value<int>? id,
    Value<int>? lessonId,
    Value<String>? situationRu,
    Value<String>? formulaRu,
    Value<String>? formulaCv,
    Value<String>? exampleCv,
    Value<String>? exampleRu,
  }) {
    return LessonPlfsCompanion(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      situationRu: situationRu ?? this.situationRu,
      formulaRu: formulaRu ?? this.formulaRu,
      formulaCv: formulaCv ?? this.formulaCv,
      exampleCv: exampleCv ?? this.exampleCv,
      exampleRu: exampleRu ?? this.exampleRu,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (situationRu.present) {
      map['situation_ru'] = Variable<String>(situationRu.value);
    }
    if (formulaRu.present) {
      map['formula_ru'] = Variable<String>(formulaRu.value);
    }
    if (formulaCv.present) {
      map['formula_cv'] = Variable<String>(formulaCv.value);
    }
    if (exampleCv.present) {
      map['example_cv'] = Variable<String>(exampleCv.value);
    }
    if (exampleRu.present) {
      map['example_ru'] = Variable<String>(exampleRu.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonPlfsCompanion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('situationRu: $situationRu, ')
          ..write('formulaRu: $formulaRu, ')
          ..write('formulaCv: $formulaCv, ')
          ..write('exampleCv: $exampleCv, ')
          ..write('exampleRu: $exampleRu')
          ..write(')'))
        .toString();
  }
}

class $LessonExercisesTable extends LessonExercises
    with TableInfo<$LessonExercisesTable, LessonExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExerciseType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ExerciseType>($LessonExercisesTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<Polarity?, String> polarity =
      GeneratedColumn<String>(
        'polarity',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Polarity?>($LessonExercisesTable.$converterpolarityn);
  static const VerificationMeta _promptRuMeta = const VerificationMeta(
    'promptRu',
  );
  @override
  late final GeneratedColumn<String> promptRu = GeneratedColumn<String>(
    'prompt_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerCvMeta = const VerificationMeta(
    'answerCv',
  );
  @override
  late final GeneratedColumn<String> answerCv = GeneratedColumn<String>(
    'answer_cv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lessonId,
    type,
    polarity,
    promptRu,
    answerCv,
    orderIndex,
    sourceKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('prompt_ru')) {
      context.handle(
        _promptRuMeta,
        promptRu.isAcceptableOrUnknown(data['prompt_ru']!, _promptRuMeta),
      );
    } else if (isInserting) {
      context.missing(_promptRuMeta);
    }
    if (data.containsKey('answer_cv')) {
      context.handle(
        _answerCvMeta,
        answerCv.isAcceptableOrUnknown(data['answer_cv']!, _answerCvMeta),
      );
    } else if (isInserting) {
      context.missing(_answerCvMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LessonExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      type: $LessonExercisesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      polarity: $LessonExercisesTable.$converterpolarityn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}polarity'],
        ),
      ),
      promptRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_ru'],
      )!,
      answerCv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_cv'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      ),
    );
  }

  @override
  $LessonExercisesTable createAlias(String alias) {
    return $LessonExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExerciseType, String, String> $convertertype =
      const EnumNameConverter<ExerciseType>(ExerciseType.values);
  static TypeConverter<Polarity, String> $converterpolarity =
      const PolarityConverter();
  static TypeConverter<Polarity?, String?> $converterpolarityn =
      NullAwareTypeConverter.wrap($converterpolarity);
}

class LessonExercise extends DataClass implements Insertable<LessonExercise> {
  final int id;
  final int lessonId;
  final ExerciseType type;
  final Polarity? polarity;
  final String promptRu;
  final String answerCv;
  final int orderIndex;
  final String? sourceKey;
  const LessonExercise({
    required this.id,
    required this.lessonId,
    required this.type,
    this.polarity,
    required this.promptRu,
    required this.answerCv,
    required this.orderIndex,
    this.sourceKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lesson_id'] = Variable<int>(lessonId);
    {
      map['type'] = Variable<String>(
        $LessonExercisesTable.$convertertype.toSql(type),
      );
    }
    if (!nullToAbsent || polarity != null) {
      map['polarity'] = Variable<String>(
        $LessonExercisesTable.$converterpolarityn.toSql(polarity),
      );
    }
    map['prompt_ru'] = Variable<String>(promptRu);
    map['answer_cv'] = Variable<String>(answerCv);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || sourceKey != null) {
      map['source_key'] = Variable<String>(sourceKey);
    }
    return map;
  }

  LessonExercisesCompanion toCompanion(bool nullToAbsent) {
    return LessonExercisesCompanion(
      id: Value(id),
      lessonId: Value(lessonId),
      type: Value(type),
      polarity: polarity == null && nullToAbsent
          ? const Value.absent()
          : Value(polarity),
      promptRu: Value(promptRu),
      answerCv: Value(answerCv),
      orderIndex: Value(orderIndex),
      sourceKey: sourceKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceKey),
    );
  }

  factory LessonExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonExercise(
      id: serializer.fromJson<int>(json['id']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      type: $LessonExercisesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      polarity: serializer.fromJson<Polarity?>(json['polarity']),
      promptRu: serializer.fromJson<String>(json['promptRu']),
      answerCv: serializer.fromJson<String>(json['answerCv']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      sourceKey: serializer.fromJson<String?>(json['sourceKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lessonId': serializer.toJson<int>(lessonId),
      'type': serializer.toJson<String>(
        $LessonExercisesTable.$convertertype.toJson(type),
      ),
      'polarity': serializer.toJson<Polarity?>(polarity),
      'promptRu': serializer.toJson<String>(promptRu),
      'answerCv': serializer.toJson<String>(answerCv),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'sourceKey': serializer.toJson<String?>(sourceKey),
    };
  }

  LessonExercise copyWith({
    int? id,
    int? lessonId,
    ExerciseType? type,
    Value<Polarity?> polarity = const Value.absent(),
    String? promptRu,
    String? answerCv,
    int? orderIndex,
    Value<String?> sourceKey = const Value.absent(),
  }) => LessonExercise(
    id: id ?? this.id,
    lessonId: lessonId ?? this.lessonId,
    type: type ?? this.type,
    polarity: polarity.present ? polarity.value : this.polarity,
    promptRu: promptRu ?? this.promptRu,
    answerCv: answerCv ?? this.answerCv,
    orderIndex: orderIndex ?? this.orderIndex,
    sourceKey: sourceKey.present ? sourceKey.value : this.sourceKey,
  );
  LessonExercise copyWithCompanion(LessonExercisesCompanion data) {
    return LessonExercise(
      id: data.id.present ? data.id.value : this.id,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      type: data.type.present ? data.type.value : this.type,
      polarity: data.polarity.present ? data.polarity.value : this.polarity,
      promptRu: data.promptRu.present ? data.promptRu.value : this.promptRu,
      answerCv: data.answerCv.present ? data.answerCv.value : this.answerCv,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonExercise(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('type: $type, ')
          ..write('polarity: $polarity, ')
          ..write('promptRu: $promptRu, ')
          ..write('answerCv: $answerCv, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('sourceKey: $sourceKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonId,
    type,
    polarity,
    promptRu,
    answerCv,
    orderIndex,
    sourceKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonExercise &&
          other.id == this.id &&
          other.lessonId == this.lessonId &&
          other.type == this.type &&
          other.polarity == this.polarity &&
          other.promptRu == this.promptRu &&
          other.answerCv == this.answerCv &&
          other.orderIndex == this.orderIndex &&
          other.sourceKey == this.sourceKey);
}

class LessonExercisesCompanion extends UpdateCompanion<LessonExercise> {
  final Value<int> id;
  final Value<int> lessonId;
  final Value<ExerciseType> type;
  final Value<Polarity?> polarity;
  final Value<String> promptRu;
  final Value<String> answerCv;
  final Value<int> orderIndex;
  final Value<String?> sourceKey;
  const LessonExercisesCompanion({
    this.id = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.type = const Value.absent(),
    this.polarity = const Value.absent(),
    this.promptRu = const Value.absent(),
    this.answerCv = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.sourceKey = const Value.absent(),
  });
  LessonExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int lessonId,
    required ExerciseType type,
    this.polarity = const Value.absent(),
    required String promptRu,
    required String answerCv,
    required int orderIndex,
    this.sourceKey = const Value.absent(),
  }) : lessonId = Value(lessonId),
       type = Value(type),
       promptRu = Value(promptRu),
       answerCv = Value(answerCv),
       orderIndex = Value(orderIndex);
  static Insertable<LessonExercise> custom({
    Expression<int>? id,
    Expression<int>? lessonId,
    Expression<String>? type,
    Expression<String>? polarity,
    Expression<String>? promptRu,
    Expression<String>? answerCv,
    Expression<int>? orderIndex,
    Expression<String>? sourceKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonId != null) 'lesson_id': lessonId,
      if (type != null) 'type': type,
      if (polarity != null) 'polarity': polarity,
      if (promptRu != null) 'prompt_ru': promptRu,
      if (answerCv != null) 'answer_cv': answerCv,
      if (orderIndex != null) 'order_index': orderIndex,
      if (sourceKey != null) 'source_key': sourceKey,
    });
  }

  LessonExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? lessonId,
    Value<ExerciseType>? type,
    Value<Polarity?>? polarity,
    Value<String>? promptRu,
    Value<String>? answerCv,
    Value<int>? orderIndex,
    Value<String?>? sourceKey,
  }) {
    return LessonExercisesCompanion(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      type: type ?? this.type,
      polarity: polarity ?? this.polarity,
      promptRu: promptRu ?? this.promptRu,
      answerCv: answerCv ?? this.answerCv,
      orderIndex: orderIndex ?? this.orderIndex,
      sourceKey: sourceKey ?? this.sourceKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $LessonExercisesTable.$convertertype.toSql(type.value),
      );
    }
    if (polarity.present) {
      map['polarity'] = Variable<String>(
        $LessonExercisesTable.$converterpolarityn.toSql(polarity.value),
      );
    }
    if (promptRu.present) {
      map['prompt_ru'] = Variable<String>(promptRu.value);
    }
    if (answerCv.present) {
      map['answer_cv'] = Variable<String>(answerCv.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonExercisesCompanion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('type: $type, ')
          ..write('polarity: $polarity, ')
          ..write('promptRu: $promptRu, ')
          ..write('answerCv: $answerCv, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('sourceKey: $sourceKey')
          ..write(')'))
        .toString();
  }
}

class $StudyCardsTable extends StudyCards
    with TableInfo<$StudyCardsTable, StudyCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lesson_exercises (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _frontRuMeta = const VerificationMeta(
    'frontRu',
  );
  @override
  late final GeneratedColumn<String> frontRu = GeneratedColumn<String>(
    'front_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backCvMeta = const VerificationMeta('backCv');
  @override
  late final GeneratedColumn<String> backCv = GeneratedColumn<String>(
    'back_cv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hintJsonMeta = const VerificationMeta(
    'hintJson',
  );
  @override
  late final GeneratedColumn<String> hintJson = GeneratedColumn<String>(
    'hint_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioKeyMeta = const VerificationMeta(
    'audioKey',
  );
  @override
  late final GeneratedColumn<String> audioKey = GeneratedColumn<String>(
    'audio_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lessonId,
    exerciseId,
    frontRu,
    backCv,
    hintJson,
    audioKey,
    sourceKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    }
    if (data.containsKey('front_ru')) {
      context.handle(
        _frontRuMeta,
        frontRu.isAcceptableOrUnknown(data['front_ru']!, _frontRuMeta),
      );
    } else if (isInserting) {
      context.missing(_frontRuMeta);
    }
    if (data.containsKey('back_cv')) {
      context.handle(
        _backCvMeta,
        backCv.isAcceptableOrUnknown(data['back_cv']!, _backCvMeta),
      );
    } else if (isInserting) {
      context.missing(_backCvMeta);
    }
    if (data.containsKey('hint_json')) {
      context.handle(
        _hintJsonMeta,
        hintJson.isAcceptableOrUnknown(data['hint_json']!, _hintJsonMeta),
      );
    }
    if (data.containsKey('audio_key')) {
      context.handle(
        _audioKeyMeta,
        audioKey.isAcceptableOrUnknown(data['audio_key']!, _audioKeyMeta),
      );
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      ),
      frontRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front_ru'],
      )!,
      backCv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back_cv'],
      )!,
      hintJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hint_json'],
      ),
      audioKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_key'],
      ),
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      ),
    );
  }

  @override
  $StudyCardsTable createAlias(String alias) {
    return $StudyCardsTable(attachedDatabase, alias);
  }
}

class StudyCard extends DataClass implements Insertable<StudyCard> {
  final int id;
  final int lessonId;
  final int? exerciseId;
  final String frontRu;
  final String backCv;
  final String? hintJson;
  final String? audioKey;
  final String? sourceKey;
  const StudyCard({
    required this.id,
    required this.lessonId,
    this.exerciseId,
    required this.frontRu,
    required this.backCv,
    this.hintJson,
    this.audioKey,
    this.sourceKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lesson_id'] = Variable<int>(lessonId);
    if (!nullToAbsent || exerciseId != null) {
      map['exercise_id'] = Variable<int>(exerciseId);
    }
    map['front_ru'] = Variable<String>(frontRu);
    map['back_cv'] = Variable<String>(backCv);
    if (!nullToAbsent || hintJson != null) {
      map['hint_json'] = Variable<String>(hintJson);
    }
    if (!nullToAbsent || audioKey != null) {
      map['audio_key'] = Variable<String>(audioKey);
    }
    if (!nullToAbsent || sourceKey != null) {
      map['source_key'] = Variable<String>(sourceKey);
    }
    return map;
  }

  StudyCardsCompanion toCompanion(bool nullToAbsent) {
    return StudyCardsCompanion(
      id: Value(id),
      lessonId: Value(lessonId),
      exerciseId: exerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseId),
      frontRu: Value(frontRu),
      backCv: Value(backCv),
      hintJson: hintJson == null && nullToAbsent
          ? const Value.absent()
          : Value(hintJson),
      audioKey: audioKey == null && nullToAbsent
          ? const Value.absent()
          : Value(audioKey),
      sourceKey: sourceKey == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceKey),
    );
  }

  factory StudyCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyCard(
      id: serializer.fromJson<int>(json['id']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      exerciseId: serializer.fromJson<int?>(json['exerciseId']),
      frontRu: serializer.fromJson<String>(json['frontRu']),
      backCv: serializer.fromJson<String>(json['backCv']),
      hintJson: serializer.fromJson<String?>(json['hintJson']),
      audioKey: serializer.fromJson<String?>(json['audioKey']),
      sourceKey: serializer.fromJson<String?>(json['sourceKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lessonId': serializer.toJson<int>(lessonId),
      'exerciseId': serializer.toJson<int?>(exerciseId),
      'frontRu': serializer.toJson<String>(frontRu),
      'backCv': serializer.toJson<String>(backCv),
      'hintJson': serializer.toJson<String?>(hintJson),
      'audioKey': serializer.toJson<String?>(audioKey),
      'sourceKey': serializer.toJson<String?>(sourceKey),
    };
  }

  StudyCard copyWith({
    int? id,
    int? lessonId,
    Value<int?> exerciseId = const Value.absent(),
    String? frontRu,
    String? backCv,
    Value<String?> hintJson = const Value.absent(),
    Value<String?> audioKey = const Value.absent(),
    Value<String?> sourceKey = const Value.absent(),
  }) => StudyCard(
    id: id ?? this.id,
    lessonId: lessonId ?? this.lessonId,
    exerciseId: exerciseId.present ? exerciseId.value : this.exerciseId,
    frontRu: frontRu ?? this.frontRu,
    backCv: backCv ?? this.backCv,
    hintJson: hintJson.present ? hintJson.value : this.hintJson,
    audioKey: audioKey.present ? audioKey.value : this.audioKey,
    sourceKey: sourceKey.present ? sourceKey.value : this.sourceKey,
  );
  StudyCard copyWithCompanion(StudyCardsCompanion data) {
    return StudyCard(
      id: data.id.present ? data.id.value : this.id,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      frontRu: data.frontRu.present ? data.frontRu.value : this.frontRu,
      backCv: data.backCv.present ? data.backCv.value : this.backCv,
      hintJson: data.hintJson.present ? data.hintJson.value : this.hintJson,
      audioKey: data.audioKey.present ? data.audioKey.value : this.audioKey,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyCard(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('frontRu: $frontRu, ')
          ..write('backCv: $backCv, ')
          ..write('hintJson: $hintJson, ')
          ..write('audioKey: $audioKey, ')
          ..write('sourceKey: $sourceKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonId,
    exerciseId,
    frontRu,
    backCv,
    hintJson,
    audioKey,
    sourceKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyCard &&
          other.id == this.id &&
          other.lessonId == this.lessonId &&
          other.exerciseId == this.exerciseId &&
          other.frontRu == this.frontRu &&
          other.backCv == this.backCv &&
          other.hintJson == this.hintJson &&
          other.audioKey == this.audioKey &&
          other.sourceKey == this.sourceKey);
}

class StudyCardsCompanion extends UpdateCompanion<StudyCard> {
  final Value<int> id;
  final Value<int> lessonId;
  final Value<int?> exerciseId;
  final Value<String> frontRu;
  final Value<String> backCv;
  final Value<String?> hintJson;
  final Value<String?> audioKey;
  final Value<String?> sourceKey;
  const StudyCardsCompanion({
    this.id = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.frontRu = const Value.absent(),
    this.backCv = const Value.absent(),
    this.hintJson = const Value.absent(),
    this.audioKey = const Value.absent(),
    this.sourceKey = const Value.absent(),
  });
  StudyCardsCompanion.insert({
    this.id = const Value.absent(),
    required int lessonId,
    this.exerciseId = const Value.absent(),
    required String frontRu,
    required String backCv,
    this.hintJson = const Value.absent(),
    this.audioKey = const Value.absent(),
    this.sourceKey = const Value.absent(),
  }) : lessonId = Value(lessonId),
       frontRu = Value(frontRu),
       backCv = Value(backCv);
  static Insertable<StudyCard> custom({
    Expression<int>? id,
    Expression<int>? lessonId,
    Expression<int>? exerciseId,
    Expression<String>? frontRu,
    Expression<String>? backCv,
    Expression<String>? hintJson,
    Expression<String>? audioKey,
    Expression<String>? sourceKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonId != null) 'lesson_id': lessonId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (frontRu != null) 'front_ru': frontRu,
      if (backCv != null) 'back_cv': backCv,
      if (hintJson != null) 'hint_json': hintJson,
      if (audioKey != null) 'audio_key': audioKey,
      if (sourceKey != null) 'source_key': sourceKey,
    });
  }

  StudyCardsCompanion copyWith({
    Value<int>? id,
    Value<int>? lessonId,
    Value<int?>? exerciseId,
    Value<String>? frontRu,
    Value<String>? backCv,
    Value<String?>? hintJson,
    Value<String?>? audioKey,
    Value<String?>? sourceKey,
  }) {
    return StudyCardsCompanion(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      exerciseId: exerciseId ?? this.exerciseId,
      frontRu: frontRu ?? this.frontRu,
      backCv: backCv ?? this.backCv,
      hintJson: hintJson ?? this.hintJson,
      audioKey: audioKey ?? this.audioKey,
      sourceKey: sourceKey ?? this.sourceKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (frontRu.present) {
      map['front_ru'] = Variable<String>(frontRu.value);
    }
    if (backCv.present) {
      map['back_cv'] = Variable<String>(backCv.value);
    }
    if (hintJson.present) {
      map['hint_json'] = Variable<String>(hintJson.value);
    }
    if (audioKey.present) {
      map['audio_key'] = Variable<String>(audioKey.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyCardsCompanion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('frontRu: $frontRu, ')
          ..write('backCv: $backCv, ')
          ..write('hintJson: $hintJson, ')
          ..write('audioKey: $audioKey, ')
          ..write('sourceKey: $sourceKey')
          ..write(')'))
        .toString();
  }
}

class $FsrsStatesTable extends FsrsStates
    with TableInfo<$FsrsStatesTable, FsrsStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FsrsStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES study_cards (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardState>($FsrsStatesTable.$converterstate);
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueUtcMeta = const VerificationMeta('dueUtc');
  @override
  late final GeneratedColumn<DateTime> dueUtc = GeneratedColumn<DateTime>(
    'due_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewUtcMeta = const VerificationMeta(
    'lastReviewUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewUtc =
      GeneratedColumn<DateTime>(
        'last_review_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    state,
    step,
    stability,
    difficulty,
    dueUtc,
    lastReviewUtc,
    reps,
    lapses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fsrs_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<FsrsStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('due_utc')) {
      context.handle(
        _dueUtcMeta,
        dueUtc.isAcceptableOrUnknown(data['due_utc']!, _dueUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_dueUtcMeta);
    }
    if (data.containsKey('last_review_utc')) {
      context.handle(
        _lastReviewUtcMeta,
        lastReviewUtc.isAcceptableOrUnknown(
          data['last_review_utc']!,
          _lastReviewUtcMeta,
        ),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId};
  @override
  FsrsStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FsrsStateRow(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      state: $FsrsStatesTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      ),
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      dueUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_utc'],
      )!,
      lastReviewUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_review_utc'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
    );
  }

  @override
  $FsrsStatesTable createAlias(String alias) {
    return $FsrsStatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardState, String, String> $converterstate =
      const EnumNameConverter<CardState>(CardState.values);
}

class FsrsStateRow extends DataClass implements Insertable<FsrsStateRow> {
  final int cardId;
  final CardState state;

  /// Learning/relearning step; null while in review.
  final int? step;
  final double? stability;
  final double? difficulty;
  final DateTime dueUtc;
  final DateTime? lastReviewUtc;
  final int reps;
  final int lapses;
  const FsrsStateRow({
    required this.cardId,
    required this.state,
    this.step,
    this.stability,
    this.difficulty,
    required this.dueUtc,
    this.lastReviewUtc,
    required this.reps,
    required this.lapses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<int>(cardId);
    {
      map['state'] = Variable<String>(
        $FsrsStatesTable.$converterstate.toSql(state),
      );
    }
    if (!nullToAbsent || step != null) {
      map['step'] = Variable<int>(step);
    }
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    map['due_utc'] = Variable<DateTime>(dueUtc);
    if (!nullToAbsent || lastReviewUtc != null) {
      map['last_review_utc'] = Variable<DateTime>(lastReviewUtc);
    }
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    return map;
  }

  FsrsStatesCompanion toCompanion(bool nullToAbsent) {
    return FsrsStatesCompanion(
      cardId: Value(cardId),
      state: Value(state),
      step: step == null && nullToAbsent ? const Value.absent() : Value(step),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      dueUtc: Value(dueUtc),
      lastReviewUtc: lastReviewUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewUtc),
      reps: Value(reps),
      lapses: Value(lapses),
    );
  }

  factory FsrsStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FsrsStateRow(
      cardId: serializer.fromJson<int>(json['cardId']),
      state: $FsrsStatesTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      step: serializer.fromJson<int?>(json['step']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      dueUtc: serializer.fromJson<DateTime>(json['dueUtc']),
      lastReviewUtc: serializer.fromJson<DateTime?>(json['lastReviewUtc']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<int>(cardId),
      'state': serializer.toJson<String>(
        $FsrsStatesTable.$converterstate.toJson(state),
      ),
      'step': serializer.toJson<int?>(step),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'dueUtc': serializer.toJson<DateTime>(dueUtc),
      'lastReviewUtc': serializer.toJson<DateTime?>(lastReviewUtc),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
    };
  }

  FsrsStateRow copyWith({
    int? cardId,
    CardState? state,
    Value<int?> step = const Value.absent(),
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    DateTime? dueUtc,
    Value<DateTime?> lastReviewUtc = const Value.absent(),
    int? reps,
    int? lapses,
  }) => FsrsStateRow(
    cardId: cardId ?? this.cardId,
    state: state ?? this.state,
    step: step.present ? step.value : this.step,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    dueUtc: dueUtc ?? this.dueUtc,
    lastReviewUtc: lastReviewUtc.present
        ? lastReviewUtc.value
        : this.lastReviewUtc,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
  );
  FsrsStateRow copyWithCompanion(FsrsStatesCompanion data) {
    return FsrsStateRow(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      state: data.state.present ? data.state.value : this.state,
      step: data.step.present ? data.step.value : this.step,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      dueUtc: data.dueUtc.present ? data.dueUtc.value : this.dueUtc,
      lastReviewUtc: data.lastReviewUtc.present
          ? data.lastReviewUtc.value
          : this.lastReviewUtc,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FsrsStateRow(')
          ..write('cardId: $cardId, ')
          ..write('state: $state, ')
          ..write('step: $step, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueUtc: $dueUtc, ')
          ..write('lastReviewUtc: $lastReviewUtc, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cardId,
    state,
    step,
    stability,
    difficulty,
    dueUtc,
    lastReviewUtc,
    reps,
    lapses,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FsrsStateRow &&
          other.cardId == this.cardId &&
          other.state == this.state &&
          other.step == this.step &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.dueUtc == this.dueUtc &&
          other.lastReviewUtc == this.lastReviewUtc &&
          other.reps == this.reps &&
          other.lapses == this.lapses);
}

class FsrsStatesCompanion extends UpdateCompanion<FsrsStateRow> {
  final Value<int> cardId;
  final Value<CardState> state;
  final Value<int?> step;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<DateTime> dueUtc;
  final Value<DateTime?> lastReviewUtc;
  final Value<int> reps;
  final Value<int> lapses;
  const FsrsStatesCompanion({
    this.cardId = const Value.absent(),
    this.state = const Value.absent(),
    this.step = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.dueUtc = const Value.absent(),
    this.lastReviewUtc = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
  });
  FsrsStatesCompanion.insert({
    this.cardId = const Value.absent(),
    required CardState state,
    this.step = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    required DateTime dueUtc,
    this.lastReviewUtc = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
  }) : state = Value(state),
       dueUtc = Value(dueUtc);
  static Insertable<FsrsStateRow> custom({
    Expression<int>? cardId,
    Expression<String>? state,
    Expression<int>? step,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<DateTime>? dueUtc,
    Expression<DateTime>? lastReviewUtc,
    Expression<int>? reps,
    Expression<int>? lapses,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (state != null) 'state': state,
      if (step != null) 'step': step,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (dueUtc != null) 'due_utc': dueUtc,
      if (lastReviewUtc != null) 'last_review_utc': lastReviewUtc,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
    });
  }

  FsrsStatesCompanion copyWith({
    Value<int>? cardId,
    Value<CardState>? state,
    Value<int?>? step,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<DateTime>? dueUtc,
    Value<DateTime?>? lastReviewUtc,
    Value<int>? reps,
    Value<int>? lapses,
  }) {
    return FsrsStatesCompanion(
      cardId: cardId ?? this.cardId,
      state: state ?? this.state,
      step: step ?? this.step,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      dueUtc: dueUtc ?? this.dueUtc,
      lastReviewUtc: lastReviewUtc ?? this.lastReviewUtc,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $FsrsStatesTable.$converterstate.toSql(state.value),
      );
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (dueUtc.present) {
      map['due_utc'] = Variable<DateTime>(dueUtc.value);
    }
    if (lastReviewUtc.present) {
      map['last_review_utc'] = Variable<DateTime>(lastReviewUtc.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FsrsStatesCompanion(')
          ..write('cardId: $cardId, ')
          ..write('state: $state, ')
          ..write('step: $step, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueUtc: $dueUtc, ')
          ..write('lastReviewUtc: $lastReviewUtc, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES study_cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    check: () => ComparableExpr(rating).isBetweenValues(1, 4),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtUtcMeta = const VerificationMeta(
    'reviewedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAtUtc =
      GeneratedColumn<DateTime>(
        'reviewed_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<InputMode, String> inputMode =
      GeneratedColumn<String>(
        'input_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InputMode>($ReviewLogsTable.$converterinputMode);
  static const VerificationMeta _cerScoreMeta = const VerificationMeta(
    'cerScore',
  );
  @override
  late final GeneratedColumn<double> cerScore = GeneratedColumn<double>(
    'cer_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prevSnapshotJsonMeta = const VerificationMeta(
    'prevSnapshotJson',
  );
  @override
  late final GeneratedColumn<String> prevSnapshotJson = GeneratedColumn<String>(
    'prev_snapshot_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    rating,
    reviewedAtUtc,
    elapsedMs,
    inputMode,
    cerScore,
    prevSnapshotJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('reviewed_at_utc')) {
      context.handle(
        _reviewedAtUtcMeta,
        reviewedAtUtc.isAcceptableOrUnknown(
          data['reviewed_at_utc']!,
          _reviewedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtUtcMeta);
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    }
    if (data.containsKey('cer_score')) {
      context.handle(
        _cerScoreMeta,
        cerScore.isAcceptableOrUnknown(data['cer_score']!, _cerScoreMeta),
      );
    }
    if (data.containsKey('prev_snapshot_json')) {
      context.handle(
        _prevSnapshotJsonMeta,
        prevSnapshotJson.isAcceptableOrUnknown(
          data['prev_snapshot_json']!,
          _prevSnapshotJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      reviewedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at_utc'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      ),
      inputMode: $ReviewLogsTable.$converterinputMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}input_mode'],
        )!,
      ),
      cerScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cer_score'],
      ),
      prevSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prev_snapshot_json'],
      ),
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<InputMode, String, String> $converterinputMode =
      const EnumNameConverter<InputMode>(InputMode.values);
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final int id;
  final int cardId;

  /// FSRS rating value: 1 again, 2 hard, 3 good, 4 easy.
  final int rating;
  final DateTime reviewedAtUtc;
  final int? elapsedMs;
  final InputMode inputMode;
  final double? cerScore;
  final String? prevSnapshotJson;
  const ReviewLogRow({
    required this.id,
    required this.cardId,
    required this.rating,
    required this.reviewedAtUtc,
    this.elapsedMs,
    required this.inputMode,
    this.cerScore,
    this.prevSnapshotJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    map['rating'] = Variable<int>(rating);
    map['reviewed_at_utc'] = Variable<DateTime>(reviewedAtUtc);
    if (!nullToAbsent || elapsedMs != null) {
      map['elapsed_ms'] = Variable<int>(elapsedMs);
    }
    {
      map['input_mode'] = Variable<String>(
        $ReviewLogsTable.$converterinputMode.toSql(inputMode),
      );
    }
    if (!nullToAbsent || cerScore != null) {
      map['cer_score'] = Variable<double>(cerScore);
    }
    if (!nullToAbsent || prevSnapshotJson != null) {
      map['prev_snapshot_json'] = Variable<String>(prevSnapshotJson);
    }
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      rating: Value(rating),
      reviewedAtUtc: Value(reviewedAtUtc),
      elapsedMs: elapsedMs == null && nullToAbsent
          ? const Value.absent()
          : Value(elapsedMs),
      inputMode: Value(inputMode),
      cerScore: cerScore == null && nullToAbsent
          ? const Value.absent()
          : Value(cerScore),
      prevSnapshotJson: prevSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(prevSnapshotJson),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      rating: serializer.fromJson<int>(json['rating']),
      reviewedAtUtc: serializer.fromJson<DateTime>(json['reviewedAtUtc']),
      elapsedMs: serializer.fromJson<int?>(json['elapsedMs']),
      inputMode: $ReviewLogsTable.$converterinputMode.fromJson(
        serializer.fromJson<String>(json['inputMode']),
      ),
      cerScore: serializer.fromJson<double?>(json['cerScore']),
      prevSnapshotJson: serializer.fromJson<String?>(json['prevSnapshotJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'rating': serializer.toJson<int>(rating),
      'reviewedAtUtc': serializer.toJson<DateTime>(reviewedAtUtc),
      'elapsedMs': serializer.toJson<int?>(elapsedMs),
      'inputMode': serializer.toJson<String>(
        $ReviewLogsTable.$converterinputMode.toJson(inputMode),
      ),
      'cerScore': serializer.toJson<double?>(cerScore),
      'prevSnapshotJson': serializer.toJson<String?>(prevSnapshotJson),
    };
  }

  ReviewLogRow copyWith({
    int? id,
    int? cardId,
    int? rating,
    DateTime? reviewedAtUtc,
    Value<int?> elapsedMs = const Value.absent(),
    InputMode? inputMode,
    Value<double?> cerScore = const Value.absent(),
    Value<String?> prevSnapshotJson = const Value.absent(),
  }) => ReviewLogRow(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    rating: rating ?? this.rating,
    reviewedAtUtc: reviewedAtUtc ?? this.reviewedAtUtc,
    elapsedMs: elapsedMs.present ? elapsedMs.value : this.elapsedMs,
    inputMode: inputMode ?? this.inputMode,
    cerScore: cerScore.present ? cerScore.value : this.cerScore,
    prevSnapshotJson: prevSnapshotJson.present
        ? prevSnapshotJson.value
        : this.prevSnapshotJson,
  );
  ReviewLogRow copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      rating: data.rating.present ? data.rating.value : this.rating,
      reviewedAtUtc: data.reviewedAtUtc.present
          ? data.reviewedAtUtc.value
          : this.reviewedAtUtc,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      inputMode: data.inputMode.present ? data.inputMode.value : this.inputMode,
      cerScore: data.cerScore.present ? data.cerScore.value : this.cerScore,
      prevSnapshotJson: data.prevSnapshotJson.present
          ? data.prevSnapshotJson.value
          : this.prevSnapshotJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAtUtc: $reviewedAtUtc, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('inputMode: $inputMode, ')
          ..write('cerScore: $cerScore, ')
          ..write('prevSnapshotJson: $prevSnapshotJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    rating,
    reviewedAtUtc,
    elapsedMs,
    inputMode,
    cerScore,
    prevSnapshotJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.rating == this.rating &&
          other.reviewedAtUtc == this.reviewedAtUtc &&
          other.elapsedMs == this.elapsedMs &&
          other.inputMode == this.inputMode &&
          other.cerScore == this.cerScore &&
          other.prevSnapshotJson == this.prevSnapshotJson);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<int> rating;
  final Value<DateTime> reviewedAtUtc;
  final Value<int?> elapsedMs;
  final Value<InputMode> inputMode;
  final Value<double?> cerScore;
  final Value<String?> prevSnapshotJson;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.rating = const Value.absent(),
    this.reviewedAtUtc = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.inputMode = const Value.absent(),
    this.cerScore = const Value.absent(),
    this.prevSnapshotJson = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required int rating,
    required DateTime reviewedAtUtc,
    this.elapsedMs = const Value.absent(),
    required InputMode inputMode,
    this.cerScore = const Value.absent(),
    this.prevSnapshotJson = const Value.absent(),
  }) : cardId = Value(cardId),
       rating = Value(rating),
       reviewedAtUtc = Value(reviewedAtUtc),
       inputMode = Value(inputMode);
  static Insertable<ReviewLogRow> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<int>? rating,
    Expression<DateTime>? reviewedAtUtc,
    Expression<int>? elapsedMs,
    Expression<String>? inputMode,
    Expression<double>? cerScore,
    Expression<String>? prevSnapshotJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (rating != null) 'rating': rating,
      if (reviewedAtUtc != null) 'reviewed_at_utc': reviewedAtUtc,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (inputMode != null) 'input_mode': inputMode,
      if (cerScore != null) 'cer_score': cerScore,
      if (prevSnapshotJson != null) 'prev_snapshot_json': prevSnapshotJson,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<int>? rating,
    Value<DateTime>? reviewedAtUtc,
    Value<int?>? elapsedMs,
    Value<InputMode>? inputMode,
    Value<double?>? cerScore,
    Value<String?>? prevSnapshotJson,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      rating: rating ?? this.rating,
      reviewedAtUtc: reviewedAtUtc ?? this.reviewedAtUtc,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      inputMode: inputMode ?? this.inputMode,
      cerScore: cerScore ?? this.cerScore,
      prevSnapshotJson: prevSnapshotJson ?? this.prevSnapshotJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (reviewedAtUtc.present) {
      map['reviewed_at_utc'] = Variable<DateTime>(reviewedAtUtc.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (inputMode.present) {
      map['input_mode'] = Variable<String>(
        $ReviewLogsTable.$converterinputMode.toSql(inputMode.value),
      );
    }
    if (cerScore.present) {
      map['cer_score'] = Variable<double>(cerScore.value);
    }
    if (prevSnapshotJson.present) {
      map['prev_snapshot_json'] = Variable<String>(prevSnapshotJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAtUtc: $reviewedAtUtc, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('inputMode: $inputMode, ')
          ..write('cerScore: $cerScore, ')
          ..write('prevSnapshotJson: $prevSnapshotJson')
          ..write(')'))
        .toString();
  }
}

class $UserHabitStateTable extends UserHabitState
    with TableInfo<$UserHabitStateTable, UserHabitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserHabitStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dailyGoalCardsMeta = const VerificationMeta(
    'dailyGoalCards',
  );
  @override
  late final GeneratedColumn<int> dailyGoalCards = GeneratedColumn<int>(
    'daily_goal_cards',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _easyStreakDaysMeta = const VerificationMeta(
    'easyStreakDays',
  );
  @override
  late final GeneratedColumn<int> easyStreakDays = GeneratedColumn<int>(
    'easy_streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currentStreakDaysMeta = const VerificationMeta(
    'currentStreakDays',
  );
  @override
  late final GeneratedColumn<int> currentStreakDays = GeneratedColumn<int>(
    'current_streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _freezeTokensMeta = const VerificationMeta(
    'freezeTokens',
  );
  @override
  late final GeneratedColumn<int> freezeTokens = GeneratedColumn<int>(
    'freeze_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastActiveDateMeta = const VerificationMeta(
    'lastActiveDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastActiveDate =
      GeneratedColumn<DateTime>(
        'last_active_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _tiredModeUsedCountMeta =
      const VerificationMeta('tiredModeUsedCount');
  @override
  late final GeneratedColumn<int> tiredModeUsedCount = GeneratedColumn<int>(
    'tired_mode_used_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyGoalCards,
    easyStreakDays,
    currentStreakDays,
    freezeTokens,
    lastActiveDate,
    tiredModeUsedCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_habit_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserHabitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('daily_goal_cards')) {
      context.handle(
        _dailyGoalCardsMeta,
        dailyGoalCards.isAcceptableOrUnknown(
          data['daily_goal_cards']!,
          _dailyGoalCardsMeta,
        ),
      );
    }
    if (data.containsKey('easy_streak_days')) {
      context.handle(
        _easyStreakDaysMeta,
        easyStreakDays.isAcceptableOrUnknown(
          data['easy_streak_days']!,
          _easyStreakDaysMeta,
        ),
      );
    }
    if (data.containsKey('current_streak_days')) {
      context.handle(
        _currentStreakDaysMeta,
        currentStreakDays.isAcceptableOrUnknown(
          data['current_streak_days']!,
          _currentStreakDaysMeta,
        ),
      );
    }
    if (data.containsKey('freeze_tokens')) {
      context.handle(
        _freezeTokensMeta,
        freezeTokens.isAcceptableOrUnknown(
          data['freeze_tokens']!,
          _freezeTokensMeta,
        ),
      );
    }
    if (data.containsKey('last_active_date')) {
      context.handle(
        _lastActiveDateMeta,
        lastActiveDate.isAcceptableOrUnknown(
          data['last_active_date']!,
          _lastActiveDateMeta,
        ),
      );
    }
    if (data.containsKey('tired_mode_used_count')) {
      context.handle(
        _tiredModeUsedCountMeta,
        tiredModeUsedCount.isAcceptableOrUnknown(
          data['tired_mode_used_count']!,
          _tiredModeUsedCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserHabitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserHabitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dailyGoalCards: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_goal_cards'],
      )!,
      easyStreakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}easy_streak_days'],
      )!,
      currentStreakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak_days'],
      )!,
      freezeTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}freeze_tokens'],
      )!,
      lastActiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_active_date'],
      ),
      tiredModeUsedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tired_mode_used_count'],
      )!,
    );
  }

  @override
  $UserHabitStateTable createAlias(String alias) {
    return $UserHabitStateTable(attachedDatabase, alias);
  }
}

class UserHabitRow extends DataClass implements Insertable<UserHabitRow> {
  final int id;
  final int dailyGoalCards;
  final int easyStreakDays;
  final int currentStreakDays;
  final int freezeTokens;

  /// Local calendar day (stored as UTC midnight) when the goal was last met.
  final DateTime? lastActiveDate;
  final int tiredModeUsedCount;
  const UserHabitRow({
    required this.id,
    required this.dailyGoalCards,
    required this.easyStreakDays,
    required this.currentStreakDays,
    required this.freezeTokens,
    this.lastActiveDate,
    required this.tiredModeUsedCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['daily_goal_cards'] = Variable<int>(dailyGoalCards);
    map['easy_streak_days'] = Variable<int>(easyStreakDays);
    map['current_streak_days'] = Variable<int>(currentStreakDays);
    map['freeze_tokens'] = Variable<int>(freezeTokens);
    if (!nullToAbsent || lastActiveDate != null) {
      map['last_active_date'] = Variable<DateTime>(lastActiveDate);
    }
    map['tired_mode_used_count'] = Variable<int>(tiredModeUsedCount);
    return map;
  }

  UserHabitStateCompanion toCompanion(bool nullToAbsent) {
    return UserHabitStateCompanion(
      id: Value(id),
      dailyGoalCards: Value(dailyGoalCards),
      easyStreakDays: Value(easyStreakDays),
      currentStreakDays: Value(currentStreakDays),
      freezeTokens: Value(freezeTokens),
      lastActiveDate: lastActiveDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastActiveDate),
      tiredModeUsedCount: Value(tiredModeUsedCount),
    );
  }

  factory UserHabitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserHabitRow(
      id: serializer.fromJson<int>(json['id']),
      dailyGoalCards: serializer.fromJson<int>(json['dailyGoalCards']),
      easyStreakDays: serializer.fromJson<int>(json['easyStreakDays']),
      currentStreakDays: serializer.fromJson<int>(json['currentStreakDays']),
      freezeTokens: serializer.fromJson<int>(json['freezeTokens']),
      lastActiveDate: serializer.fromJson<DateTime?>(json['lastActiveDate']),
      tiredModeUsedCount: serializer.fromJson<int>(json['tiredModeUsedCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dailyGoalCards': serializer.toJson<int>(dailyGoalCards),
      'easyStreakDays': serializer.toJson<int>(easyStreakDays),
      'currentStreakDays': serializer.toJson<int>(currentStreakDays),
      'freezeTokens': serializer.toJson<int>(freezeTokens),
      'lastActiveDate': serializer.toJson<DateTime?>(lastActiveDate),
      'tiredModeUsedCount': serializer.toJson<int>(tiredModeUsedCount),
    };
  }

  UserHabitRow copyWith({
    int? id,
    int? dailyGoalCards,
    int? easyStreakDays,
    int? currentStreakDays,
    int? freezeTokens,
    Value<DateTime?> lastActiveDate = const Value.absent(),
    int? tiredModeUsedCount,
  }) => UserHabitRow(
    id: id ?? this.id,
    dailyGoalCards: dailyGoalCards ?? this.dailyGoalCards,
    easyStreakDays: easyStreakDays ?? this.easyStreakDays,
    currentStreakDays: currentStreakDays ?? this.currentStreakDays,
    freezeTokens: freezeTokens ?? this.freezeTokens,
    lastActiveDate: lastActiveDate.present
        ? lastActiveDate.value
        : this.lastActiveDate,
    tiredModeUsedCount: tiredModeUsedCount ?? this.tiredModeUsedCount,
  );
  UserHabitRow copyWithCompanion(UserHabitStateCompanion data) {
    return UserHabitRow(
      id: data.id.present ? data.id.value : this.id,
      dailyGoalCards: data.dailyGoalCards.present
          ? data.dailyGoalCards.value
          : this.dailyGoalCards,
      easyStreakDays: data.easyStreakDays.present
          ? data.easyStreakDays.value
          : this.easyStreakDays,
      currentStreakDays: data.currentStreakDays.present
          ? data.currentStreakDays.value
          : this.currentStreakDays,
      freezeTokens: data.freezeTokens.present
          ? data.freezeTokens.value
          : this.freezeTokens,
      lastActiveDate: data.lastActiveDate.present
          ? data.lastActiveDate.value
          : this.lastActiveDate,
      tiredModeUsedCount: data.tiredModeUsedCount.present
          ? data.tiredModeUsedCount.value
          : this.tiredModeUsedCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserHabitRow(')
          ..write('id: $id, ')
          ..write('dailyGoalCards: $dailyGoalCards, ')
          ..write('easyStreakDays: $easyStreakDays, ')
          ..write('currentStreakDays: $currentStreakDays, ')
          ..write('freezeTokens: $freezeTokens, ')
          ..write('lastActiveDate: $lastActiveDate, ')
          ..write('tiredModeUsedCount: $tiredModeUsedCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dailyGoalCards,
    easyStreakDays,
    currentStreakDays,
    freezeTokens,
    lastActiveDate,
    tiredModeUsedCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserHabitRow &&
          other.id == this.id &&
          other.dailyGoalCards == this.dailyGoalCards &&
          other.easyStreakDays == this.easyStreakDays &&
          other.currentStreakDays == this.currentStreakDays &&
          other.freezeTokens == this.freezeTokens &&
          other.lastActiveDate == this.lastActiveDate &&
          other.tiredModeUsedCount == this.tiredModeUsedCount);
}

class UserHabitStateCompanion extends UpdateCompanion<UserHabitRow> {
  final Value<int> id;
  final Value<int> dailyGoalCards;
  final Value<int> easyStreakDays;
  final Value<int> currentStreakDays;
  final Value<int> freezeTokens;
  final Value<DateTime?> lastActiveDate;
  final Value<int> tiredModeUsedCount;
  const UserHabitStateCompanion({
    this.id = const Value.absent(),
    this.dailyGoalCards = const Value.absent(),
    this.easyStreakDays = const Value.absent(),
    this.currentStreakDays = const Value.absent(),
    this.freezeTokens = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
    this.tiredModeUsedCount = const Value.absent(),
  });
  UserHabitStateCompanion.insert({
    this.id = const Value.absent(),
    this.dailyGoalCards = const Value.absent(),
    this.easyStreakDays = const Value.absent(),
    this.currentStreakDays = const Value.absent(),
    this.freezeTokens = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
    this.tiredModeUsedCount = const Value.absent(),
  });
  static Insertable<UserHabitRow> custom({
    Expression<int>? id,
    Expression<int>? dailyGoalCards,
    Expression<int>? easyStreakDays,
    Expression<int>? currentStreakDays,
    Expression<int>? freezeTokens,
    Expression<DateTime>? lastActiveDate,
    Expression<int>? tiredModeUsedCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyGoalCards != null) 'daily_goal_cards': dailyGoalCards,
      if (easyStreakDays != null) 'easy_streak_days': easyStreakDays,
      if (currentStreakDays != null) 'current_streak_days': currentStreakDays,
      if (freezeTokens != null) 'freeze_tokens': freezeTokens,
      if (lastActiveDate != null) 'last_active_date': lastActiveDate,
      if (tiredModeUsedCount != null)
        'tired_mode_used_count': tiredModeUsedCount,
    });
  }

  UserHabitStateCompanion copyWith({
    Value<int>? id,
    Value<int>? dailyGoalCards,
    Value<int>? easyStreakDays,
    Value<int>? currentStreakDays,
    Value<int>? freezeTokens,
    Value<DateTime?>? lastActiveDate,
    Value<int>? tiredModeUsedCount,
  }) {
    return UserHabitStateCompanion(
      id: id ?? this.id,
      dailyGoalCards: dailyGoalCards ?? this.dailyGoalCards,
      easyStreakDays: easyStreakDays ?? this.easyStreakDays,
      currentStreakDays: currentStreakDays ?? this.currentStreakDays,
      freezeTokens: freezeTokens ?? this.freezeTokens,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      tiredModeUsedCount: tiredModeUsedCount ?? this.tiredModeUsedCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dailyGoalCards.present) {
      map['daily_goal_cards'] = Variable<int>(dailyGoalCards.value);
    }
    if (easyStreakDays.present) {
      map['easy_streak_days'] = Variable<int>(easyStreakDays.value);
    }
    if (currentStreakDays.present) {
      map['current_streak_days'] = Variable<int>(currentStreakDays.value);
    }
    if (freezeTokens.present) {
      map['freeze_tokens'] = Variable<int>(freezeTokens.value);
    }
    if (lastActiveDate.present) {
      map['last_active_date'] = Variable<DateTime>(lastActiveDate.value);
    }
    if (tiredModeUsedCount.present) {
      map['tired_mode_used_count'] = Variable<int>(tiredModeUsedCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserHabitStateCompanion(')
          ..write('id: $id, ')
          ..write('dailyGoalCards: $dailyGoalCards, ')
          ..write('easyStreakDays: $easyStreakDays, ')
          ..write('currentStreakDays: $currentStreakDays, ')
          ..write('freezeTokens: $freezeTokens, ')
          ..write('lastActiveDate: $lastActiveDate, ')
          ..write('tiredModeUsedCount: $tiredModeUsedCount')
          ..write(')'))
        .toString();
  }
}

class $HumorTipsTable extends HumorTips
    with TableInfo<$HumorTipsTable, HumorTip> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HumorTipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jokeTextMeta = const VerificationMeta(
    'jokeText',
  );
  @override
  late final GeneratedColumn<String> jokeText = GeneratedColumn<String>(
    'joke_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _techniqueTagMeta = const VerificationMeta(
    'techniqueTag',
  );
  @override
  late final GeneratedColumn<String> techniqueTag = GeneratedColumn<String>(
    'technique_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shownCountMeta = const VerificationMeta(
    'shownCount',
  );
  @override
  late final GeneratedColumn<int> shownCount = GeneratedColumn<int>(
    'shown_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastShownUtcMeta = const VerificationMeta(
    'lastShownUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastShownUtc = GeneratedColumn<DateTime>(
    'last_shown_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    jokeText,
    techniqueTag,
    shownCount,
    lastShownUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'humor_tips';
  @override
  VerificationContext validateIntegrity(
    Insertable<HumorTip> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('joke_text')) {
      context.handle(
        _jokeTextMeta,
        jokeText.isAcceptableOrUnknown(data['joke_text']!, _jokeTextMeta),
      );
    } else if (isInserting) {
      context.missing(_jokeTextMeta);
    }
    if (data.containsKey('technique_tag')) {
      context.handle(
        _techniqueTagMeta,
        techniqueTag.isAcceptableOrUnknown(
          data['technique_tag']!,
          _techniqueTagMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_techniqueTagMeta);
    }
    if (data.containsKey('shown_count')) {
      context.handle(
        _shownCountMeta,
        shownCount.isAcceptableOrUnknown(data['shown_count']!, _shownCountMeta),
      );
    }
    if (data.containsKey('last_shown_utc')) {
      context.handle(
        _lastShownUtcMeta,
        lastShownUtc.isAcceptableOrUnknown(
          data['last_shown_utc']!,
          _lastShownUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HumorTip map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HumorTip(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      jokeText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}joke_text'],
      )!,
      techniqueTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}technique_tag'],
      )!,
      shownCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shown_count'],
      )!,
      lastShownUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_shown_utc'],
      ),
    );
  }

  @override
  $HumorTipsTable createAlias(String alias) {
    return $HumorTipsTable(attachedDatabase, alias);
  }
}

class HumorTip extends DataClass implements Insertable<HumorTip> {
  final int id;
  final String category;
  final String jokeText;
  final String techniqueTag;
  final int shownCount;
  final DateTime? lastShownUtc;
  const HumorTip({
    required this.id,
    required this.category,
    required this.jokeText,
    required this.techniqueTag,
    required this.shownCount,
    this.lastShownUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category'] = Variable<String>(category);
    map['joke_text'] = Variable<String>(jokeText);
    map['technique_tag'] = Variable<String>(techniqueTag);
    map['shown_count'] = Variable<int>(shownCount);
    if (!nullToAbsent || lastShownUtc != null) {
      map['last_shown_utc'] = Variable<DateTime>(lastShownUtc);
    }
    return map;
  }

  HumorTipsCompanion toCompanion(bool nullToAbsent) {
    return HumorTipsCompanion(
      id: Value(id),
      category: Value(category),
      jokeText: Value(jokeText),
      techniqueTag: Value(techniqueTag),
      shownCount: Value(shownCount),
      lastShownUtc: lastShownUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastShownUtc),
    );
  }

  factory HumorTip.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HumorTip(
      id: serializer.fromJson<int>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      jokeText: serializer.fromJson<String>(json['jokeText']),
      techniqueTag: serializer.fromJson<String>(json['techniqueTag']),
      shownCount: serializer.fromJson<int>(json['shownCount']),
      lastShownUtc: serializer.fromJson<DateTime?>(json['lastShownUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'category': serializer.toJson<String>(category),
      'jokeText': serializer.toJson<String>(jokeText),
      'techniqueTag': serializer.toJson<String>(techniqueTag),
      'shownCount': serializer.toJson<int>(shownCount),
      'lastShownUtc': serializer.toJson<DateTime?>(lastShownUtc),
    };
  }

  HumorTip copyWith({
    int? id,
    String? category,
    String? jokeText,
    String? techniqueTag,
    int? shownCount,
    Value<DateTime?> lastShownUtc = const Value.absent(),
  }) => HumorTip(
    id: id ?? this.id,
    category: category ?? this.category,
    jokeText: jokeText ?? this.jokeText,
    techniqueTag: techniqueTag ?? this.techniqueTag,
    shownCount: shownCount ?? this.shownCount,
    lastShownUtc: lastShownUtc.present ? lastShownUtc.value : this.lastShownUtc,
  );
  HumorTip copyWithCompanion(HumorTipsCompanion data) {
    return HumorTip(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      jokeText: data.jokeText.present ? data.jokeText.value : this.jokeText,
      techniqueTag: data.techniqueTag.present
          ? data.techniqueTag.value
          : this.techniqueTag,
      shownCount: data.shownCount.present
          ? data.shownCount.value
          : this.shownCount,
      lastShownUtc: data.lastShownUtc.present
          ? data.lastShownUtc.value
          : this.lastShownUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HumorTip(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('jokeText: $jokeText, ')
          ..write('techniqueTag: $techniqueTag, ')
          ..write('shownCount: $shownCount, ')
          ..write('lastShownUtc: $lastShownUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    jokeText,
    techniqueTag,
    shownCount,
    lastShownUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HumorTip &&
          other.id == this.id &&
          other.category == this.category &&
          other.jokeText == this.jokeText &&
          other.techniqueTag == this.techniqueTag &&
          other.shownCount == this.shownCount &&
          other.lastShownUtc == this.lastShownUtc);
}

class HumorTipsCompanion extends UpdateCompanion<HumorTip> {
  final Value<int> id;
  final Value<String> category;
  final Value<String> jokeText;
  final Value<String> techniqueTag;
  final Value<int> shownCount;
  final Value<DateTime?> lastShownUtc;
  const HumorTipsCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.jokeText = const Value.absent(),
    this.techniqueTag = const Value.absent(),
    this.shownCount = const Value.absent(),
    this.lastShownUtc = const Value.absent(),
  });
  HumorTipsCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    required String jokeText,
    required String techniqueTag,
    this.shownCount = const Value.absent(),
    this.lastShownUtc = const Value.absent(),
  }) : category = Value(category),
       jokeText = Value(jokeText),
       techniqueTag = Value(techniqueTag);
  static Insertable<HumorTip> custom({
    Expression<int>? id,
    Expression<String>? category,
    Expression<String>? jokeText,
    Expression<String>? techniqueTag,
    Expression<int>? shownCount,
    Expression<DateTime>? lastShownUtc,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (jokeText != null) 'joke_text': jokeText,
      if (techniqueTag != null) 'technique_tag': techniqueTag,
      if (shownCount != null) 'shown_count': shownCount,
      if (lastShownUtc != null) 'last_shown_utc': lastShownUtc,
    });
  }

  HumorTipsCompanion copyWith({
    Value<int>? id,
    Value<String>? category,
    Value<String>? jokeText,
    Value<String>? techniqueTag,
    Value<int>? shownCount,
    Value<DateTime?>? lastShownUtc,
  }) {
    return HumorTipsCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      jokeText: jokeText ?? this.jokeText,
      techniqueTag: techniqueTag ?? this.techniqueTag,
      shownCount: shownCount ?? this.shownCount,
      lastShownUtc: lastShownUtc ?? this.lastShownUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (jokeText.present) {
      map['joke_text'] = Variable<String>(jokeText.value);
    }
    if (techniqueTag.present) {
      map['technique_tag'] = Variable<String>(techniqueTag.value);
    }
    if (shownCount.present) {
      map['shown_count'] = Variable<int>(shownCount.value);
    }
    if (lastShownUtc.present) {
      map['last_shown_utc'] = Variable<DateTime>(lastShownUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HumorTipsCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('jokeText: $jokeText, ')
          ..write('techniqueTag: $techniqueTag, ')
          ..write('shownCount: $shownCount, ')
          ..write('lastShownUtc: $lastShownUtc')
          ..write(')'))
        .toString();
  }
}

class $B1PlusItemsTable extends B1PlusItems
    with TableInfo<$B1PlusItemsTable, B1PlusItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $B1PlusItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<B1PlusContentType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<B1PlusContentType>($B1PlusItemsTable.$convertertype);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('B1+'),
  );
  static const VerificationMeta _bodyCvMeta = const VerificationMeta('bodyCv');
  @override
  late final GeneratedColumn<String> bodyCv = GeneratedColumn<String>(
    'body_cv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationRuMeta = const VerificationMeta(
    'translationRu',
  );
  @override
  late final GeneratedColumn<String> translationRu = GeneratedColumn<String>(
    'translation_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _audioKeyMeta = const VerificationMeta(
    'audioKey',
  );
  @override
  late final GeneratedColumn<String> audioKey = GeneratedColumn<String>(
    'audio_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    level,
    bodyCv,
    translationRu,
    audioKey,
    metadataJson,
    orderIndex,
    isCompleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'b1_plus_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<B1PlusItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('body_cv')) {
      context.handle(
        _bodyCvMeta,
        bodyCv.isAcceptableOrUnknown(data['body_cv']!, _bodyCvMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyCvMeta);
    }
    if (data.containsKey('translation_ru')) {
      context.handle(
        _translationRuMeta,
        translationRu.isAcceptableOrUnknown(
          data['translation_ru']!,
          _translationRuMeta,
        ),
      );
    }
    if (data.containsKey('audio_key')) {
      context.handle(
        _audioKeyMeta,
        audioKey.isAcceptableOrUnknown(data['audio_key']!, _audioKeyMeta),
      );
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  B1PlusItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return B1PlusItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $B1PlusItemsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      bodyCv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_cv'],
      )!,
      translationRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_ru'],
      )!,
      audioKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_key'],
      ),
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
    );
  }

  @override
  $B1PlusItemsTable createAlias(String alias) {
    return $B1PlusItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<B1PlusContentType, String, String> $convertertype =
      const EnumNameConverter<B1PlusContentType>(B1PlusContentType.values);
}

class B1PlusItem extends DataClass implements Insertable<B1PlusItem> {
  final int id;
  final B1PlusContentType type;
  final String title;
  final String level;
  final String bodyCv;
  final String translationRu;
  final String? audioKey;
  final String metadataJson;
  final int orderIndex;
  final bool isCompleted;
  const B1PlusItem({
    required this.id,
    required this.type,
    required this.title,
    required this.level,
    required this.bodyCv,
    required this.translationRu,
    this.audioKey,
    required this.metadataJson,
    required this.orderIndex,
    required this.isCompleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>(
        $B1PlusItemsTable.$convertertype.toSql(type),
      );
    }
    map['title'] = Variable<String>(title);
    map['level'] = Variable<String>(level);
    map['body_cv'] = Variable<String>(bodyCv);
    map['translation_ru'] = Variable<String>(translationRu);
    if (!nullToAbsent || audioKey != null) {
      map['audio_key'] = Variable<String>(audioKey);
    }
    map['metadata_json'] = Variable<String>(metadataJson);
    map['order_index'] = Variable<int>(orderIndex);
    map['is_completed'] = Variable<bool>(isCompleted);
    return map;
  }

  B1PlusItemsCompanion toCompanion(bool nullToAbsent) {
    return B1PlusItemsCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      level: Value(level),
      bodyCv: Value(bodyCv),
      translationRu: Value(translationRu),
      audioKey: audioKey == null && nullToAbsent
          ? const Value.absent()
          : Value(audioKey),
      metadataJson: Value(metadataJson),
      orderIndex: Value(orderIndex),
      isCompleted: Value(isCompleted),
    );
  }

  factory B1PlusItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return B1PlusItem(
      id: serializer.fromJson<int>(json['id']),
      type: $B1PlusItemsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      title: serializer.fromJson<String>(json['title']),
      level: serializer.fromJson<String>(json['level']),
      bodyCv: serializer.fromJson<String>(json['bodyCv']),
      translationRu: serializer.fromJson<String>(json['translationRu']),
      audioKey: serializer.fromJson<String?>(json['audioKey']),
      metadataJson: serializer.fromJson<String>(json['metadataJson']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(
        $B1PlusItemsTable.$convertertype.toJson(type),
      ),
      'title': serializer.toJson<String>(title),
      'level': serializer.toJson<String>(level),
      'bodyCv': serializer.toJson<String>(bodyCv),
      'translationRu': serializer.toJson<String>(translationRu),
      'audioKey': serializer.toJson<String?>(audioKey),
      'metadataJson': serializer.toJson<String>(metadataJson),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'isCompleted': serializer.toJson<bool>(isCompleted),
    };
  }

  B1PlusItem copyWith({
    int? id,
    B1PlusContentType? type,
    String? title,
    String? level,
    String? bodyCv,
    String? translationRu,
    Value<String?> audioKey = const Value.absent(),
    String? metadataJson,
    int? orderIndex,
    bool? isCompleted,
  }) => B1PlusItem(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    level: level ?? this.level,
    bodyCv: bodyCv ?? this.bodyCv,
    translationRu: translationRu ?? this.translationRu,
    audioKey: audioKey.present ? audioKey.value : this.audioKey,
    metadataJson: metadataJson ?? this.metadataJson,
    orderIndex: orderIndex ?? this.orderIndex,
    isCompleted: isCompleted ?? this.isCompleted,
  );
  B1PlusItem copyWithCompanion(B1PlusItemsCompanion data) {
    return B1PlusItem(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      level: data.level.present ? data.level.value : this.level,
      bodyCv: data.bodyCv.present ? data.bodyCv.value : this.bodyCv,
      translationRu: data.translationRu.present
          ? data.translationRu.value
          : this.translationRu,
      audioKey: data.audioKey.present ? data.audioKey.value : this.audioKey,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('B1PlusItem(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('bodyCv: $bodyCv, ')
          ..write('translationRu: $translationRu, ')
          ..write('audioKey: $audioKey, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('isCompleted: $isCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    level,
    bodyCv,
    translationRu,
    audioKey,
    metadataJson,
    orderIndex,
    isCompleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is B1PlusItem &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.level == this.level &&
          other.bodyCv == this.bodyCv &&
          other.translationRu == this.translationRu &&
          other.audioKey == this.audioKey &&
          other.metadataJson == this.metadataJson &&
          other.orderIndex == this.orderIndex &&
          other.isCompleted == this.isCompleted);
}

class B1PlusItemsCompanion extends UpdateCompanion<B1PlusItem> {
  final Value<int> id;
  final Value<B1PlusContentType> type;
  final Value<String> title;
  final Value<String> level;
  final Value<String> bodyCv;
  final Value<String> translationRu;
  final Value<String?> audioKey;
  final Value<String> metadataJson;
  final Value<int> orderIndex;
  final Value<bool> isCompleted;
  const B1PlusItemsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.level = const Value.absent(),
    this.bodyCv = const Value.absent(),
    this.translationRu = const Value.absent(),
    this.audioKey = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.isCompleted = const Value.absent(),
  });
  B1PlusItemsCompanion.insert({
    this.id = const Value.absent(),
    required B1PlusContentType type,
    required String title,
    this.level = const Value.absent(),
    required String bodyCv,
    this.translationRu = const Value.absent(),
    this.audioKey = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.isCompleted = const Value.absent(),
  }) : type = Value(type),
       title = Value(title),
       bodyCv = Value(bodyCv);
  static Insertable<B1PlusItem> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? level,
    Expression<String>? bodyCv,
    Expression<String>? translationRu,
    Expression<String>? audioKey,
    Expression<String>? metadataJson,
    Expression<int>? orderIndex,
    Expression<bool>? isCompleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (level != null) 'level': level,
      if (bodyCv != null) 'body_cv': bodyCv,
      if (translationRu != null) 'translation_ru': translationRu,
      if (audioKey != null) 'audio_key': audioKey,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (orderIndex != null) 'order_index': orderIndex,
      if (isCompleted != null) 'is_completed': isCompleted,
    });
  }

  B1PlusItemsCompanion copyWith({
    Value<int>? id,
    Value<B1PlusContentType>? type,
    Value<String>? title,
    Value<String>? level,
    Value<String>? bodyCv,
    Value<String>? translationRu,
    Value<String?>? audioKey,
    Value<String>? metadataJson,
    Value<int>? orderIndex,
    Value<bool>? isCompleted,
  }) {
    return B1PlusItemsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      level: level ?? this.level,
      bodyCv: bodyCv ?? this.bodyCv,
      translationRu: translationRu ?? this.translationRu,
      audioKey: audioKey ?? this.audioKey,
      metadataJson: metadataJson ?? this.metadataJson,
      orderIndex: orderIndex ?? this.orderIndex,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $B1PlusItemsTable.$convertertype.toSql(type.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (bodyCv.present) {
      map['body_cv'] = Variable<String>(bodyCv.value);
    }
    if (translationRu.present) {
      map['translation_ru'] = Variable<String>(translationRu.value);
    }
    if (audioKey.present) {
      map['audio_key'] = Variable<String>(audioKey.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('B1PlusItemsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('level: $level, ')
          ..write('bodyCv: $bodyCv, ')
          ..write('translationRu: $translationRu, ')
          ..write('audioKey: $audioKey, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('isCompleted: $isCompleted')
          ..write(')'))
        .toString();
  }
}

class $DictionaryEntriesTable extends DictionaryEntries
    with TableInfo<$DictionaryEntriesTable, DictionaryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictionaryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lemmaCvMeta = const VerificationMeta(
    'lemmaCv',
  );
  @override
  late final GeneratedColumn<String> lemmaCv = GeneratedColumn<String>(
    'lemma_cv',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationRuMeta = const VerificationMeta(
    'translationRu',
  );
  @override
  late final GeneratedColumn<String> translationRu = GeneratedColumn<String>(
    'translation_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partOfSpeechMeta = const VerificationMeta(
    'partOfSpeech',
  );
  @override
  late final GeneratedColumn<String> partOfSpeech = GeneratedColumn<String>(
    'part_of_speech',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleCvMeta = const VerificationMeta(
    'exampleCv',
  );
  @override
  late final GeneratedColumn<String> exampleCv = GeneratedColumn<String>(
    'example_cv',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lemmaCv,
    translationRu,
    partOfSpeech,
    exampleCv,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictionaryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lemma_cv')) {
      context.handle(
        _lemmaCvMeta,
        lemmaCv.isAcceptableOrUnknown(data['lemma_cv']!, _lemmaCvMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaCvMeta);
    }
    if (data.containsKey('translation_ru')) {
      context.handle(
        _translationRuMeta,
        translationRu.isAcceptableOrUnknown(
          data['translation_ru']!,
          _translationRuMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationRuMeta);
    }
    if (data.containsKey('part_of_speech')) {
      context.handle(
        _partOfSpeechMeta,
        partOfSpeech.isAcceptableOrUnknown(
          data['part_of_speech']!,
          _partOfSpeechMeta,
        ),
      );
    }
    if (data.containsKey('example_cv')) {
      context.handle(
        _exampleCvMeta,
        exampleCv.isAcceptableOrUnknown(data['example_cv']!, _exampleCvMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictionaryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictionaryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lemmaCv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma_cv'],
      )!,
      translationRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_ru'],
      )!,
      partOfSpeech: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_of_speech'],
      ),
      exampleCv: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_cv'],
      ),
    );
  }

  @override
  $DictionaryEntriesTable createAlias(String alias) {
    return $DictionaryEntriesTable(attachedDatabase, alias);
  }
}

class DictionaryEntry extends DataClass implements Insertable<DictionaryEntry> {
  final int id;
  final String lemmaCv;
  final String translationRu;
  final String? partOfSpeech;
  final String? exampleCv;
  const DictionaryEntry({
    required this.id,
    required this.lemmaCv,
    required this.translationRu,
    this.partOfSpeech,
    this.exampleCv,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lemma_cv'] = Variable<String>(lemmaCv);
    map['translation_ru'] = Variable<String>(translationRu);
    if (!nullToAbsent || partOfSpeech != null) {
      map['part_of_speech'] = Variable<String>(partOfSpeech);
    }
    if (!nullToAbsent || exampleCv != null) {
      map['example_cv'] = Variable<String>(exampleCv);
    }
    return map;
  }

  DictionaryEntriesCompanion toCompanion(bool nullToAbsent) {
    return DictionaryEntriesCompanion(
      id: Value(id),
      lemmaCv: Value(lemmaCv),
      translationRu: Value(translationRu),
      partOfSpeech: partOfSpeech == null && nullToAbsent
          ? const Value.absent()
          : Value(partOfSpeech),
      exampleCv: exampleCv == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleCv),
    );
  }

  factory DictionaryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictionaryEntry(
      id: serializer.fromJson<int>(json['id']),
      lemmaCv: serializer.fromJson<String>(json['lemmaCv']),
      translationRu: serializer.fromJson<String>(json['translationRu']),
      partOfSpeech: serializer.fromJson<String?>(json['partOfSpeech']),
      exampleCv: serializer.fromJson<String?>(json['exampleCv']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lemmaCv': serializer.toJson<String>(lemmaCv),
      'translationRu': serializer.toJson<String>(translationRu),
      'partOfSpeech': serializer.toJson<String?>(partOfSpeech),
      'exampleCv': serializer.toJson<String?>(exampleCv),
    };
  }

  DictionaryEntry copyWith({
    int? id,
    String? lemmaCv,
    String? translationRu,
    Value<String?> partOfSpeech = const Value.absent(),
    Value<String?> exampleCv = const Value.absent(),
  }) => DictionaryEntry(
    id: id ?? this.id,
    lemmaCv: lemmaCv ?? this.lemmaCv,
    translationRu: translationRu ?? this.translationRu,
    partOfSpeech: partOfSpeech.present ? partOfSpeech.value : this.partOfSpeech,
    exampleCv: exampleCv.present ? exampleCv.value : this.exampleCv,
  );
  DictionaryEntry copyWithCompanion(DictionaryEntriesCompanion data) {
    return DictionaryEntry(
      id: data.id.present ? data.id.value : this.id,
      lemmaCv: data.lemmaCv.present ? data.lemmaCv.value : this.lemmaCv,
      translationRu: data.translationRu.present
          ? data.translationRu.value
          : this.translationRu,
      partOfSpeech: data.partOfSpeech.present
          ? data.partOfSpeech.value
          : this.partOfSpeech,
      exampleCv: data.exampleCv.present ? data.exampleCv.value : this.exampleCv,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryEntry(')
          ..write('id: $id, ')
          ..write('lemmaCv: $lemmaCv, ')
          ..write('translationRu: $translationRu, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('exampleCv: $exampleCv')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, lemmaCv, translationRu, partOfSpeech, exampleCv);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictionaryEntry &&
          other.id == this.id &&
          other.lemmaCv == this.lemmaCv &&
          other.translationRu == this.translationRu &&
          other.partOfSpeech == this.partOfSpeech &&
          other.exampleCv == this.exampleCv);
}

class DictionaryEntriesCompanion extends UpdateCompanion<DictionaryEntry> {
  final Value<int> id;
  final Value<String> lemmaCv;
  final Value<String> translationRu;
  final Value<String?> partOfSpeech;
  final Value<String?> exampleCv;
  const DictionaryEntriesCompanion({
    this.id = const Value.absent(),
    this.lemmaCv = const Value.absent(),
    this.translationRu = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    this.exampleCv = const Value.absent(),
  });
  DictionaryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String lemmaCv,
    required String translationRu,
    this.partOfSpeech = const Value.absent(),
    this.exampleCv = const Value.absent(),
  }) : lemmaCv = Value(lemmaCv),
       translationRu = Value(translationRu);
  static Insertable<DictionaryEntry> custom({
    Expression<int>? id,
    Expression<String>? lemmaCv,
    Expression<String>? translationRu,
    Expression<String>? partOfSpeech,
    Expression<String>? exampleCv,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lemmaCv != null) 'lemma_cv': lemmaCv,
      if (translationRu != null) 'translation_ru': translationRu,
      if (partOfSpeech != null) 'part_of_speech': partOfSpeech,
      if (exampleCv != null) 'example_cv': exampleCv,
    });
  }

  DictionaryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? lemmaCv,
    Value<String>? translationRu,
    Value<String?>? partOfSpeech,
    Value<String?>? exampleCv,
  }) {
    return DictionaryEntriesCompanion(
      id: id ?? this.id,
      lemmaCv: lemmaCv ?? this.lemmaCv,
      translationRu: translationRu ?? this.translationRu,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      exampleCv: exampleCv ?? this.exampleCv,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lemmaCv.present) {
      map['lemma_cv'] = Variable<String>(lemmaCv.value);
    }
    if (translationRu.present) {
      map['translation_ru'] = Variable<String>(translationRu.value);
    }
    if (partOfSpeech.present) {
      map['part_of_speech'] = Variable<String>(partOfSpeech.value);
    }
    if (exampleCv.present) {
      map['example_cv'] = Variable<String>(exampleCv.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('lemmaCv: $lemmaCv, ')
          ..write('translationRu: $translationRu, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('exampleCv: $exampleCv')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaRow extends DataClass implements Insertable<AppMetaRow> {
  final String key;
  final String value;
  const AppMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaRow copyWith({String? key, String? value}) =>
      AppMetaRow(key: key ?? this.key, value: value ?? this.value);
  AppMetaRow copyWithCompanion(AppMetaCompanion data) {
    return AppMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LessonsTable lessons = $LessonsTable(this);
  late final $LessonPlfsTable lessonPlfs = $LessonPlfsTable(this);
  late final $LessonExercisesTable lessonExercises = $LessonExercisesTable(
    this,
  );
  late final $StudyCardsTable studyCards = $StudyCardsTable(this);
  late final $FsrsStatesTable fsrsStates = $FsrsStatesTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $UserHabitStateTable userHabitState = $UserHabitStateTable(this);
  late final $HumorTipsTable humorTips = $HumorTipsTable(this);
  late final $B1PlusItemsTable b1PlusItems = $B1PlusItemsTable(this);
  late final $DictionaryEntriesTable dictionaryEntries =
      $DictionaryEntriesTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final Index lessonPlfsLessonId = Index(
    'lesson_plfs_lesson_id',
    'CREATE INDEX lesson_plfs_lesson_id ON lesson_plfs (lesson_id)',
  );
  late final Index lessonExercisesLessonOrder = Index(
    'lesson_exercises_lesson_order',
    'CREATE INDEX lesson_exercises_lesson_order ON lesson_exercises (lesson_id, order_index)',
  );
  late final Index studyCardsLessonId = Index(
    'study_cards_lesson_id',
    'CREATE INDEX study_cards_lesson_id ON study_cards (lesson_id)',
  );
  late final Index fsrsStatesDueReps = Index(
    'fsrs_states_due_reps',
    'CREATE INDEX fsrs_states_due_reps ON fsrs_states (due_utc, reps)',
  );
  late final Index reviewLogsReviewedAt = Index(
    'review_logs_reviewed_at',
    'CREATE INDEX review_logs_reviewed_at ON review_logs (reviewed_at_utc)',
  );
  late final Index reviewLogsCardId = Index(
    'review_logs_card_id',
    'CREATE INDEX review_logs_card_id ON review_logs (card_id)',
  );
  late final Index b1PlusItemsType = Index(
    'b1_plus_items_type',
    'CREATE INDEX b1_plus_items_type ON b1_plus_items (type, order_index)',
  );
  late final Index dictionaryEntriesCv = Index(
    'dictionary_entries_cv',
    'CREATE INDEX dictionary_entries_cv ON dictionary_entries (lemma_cv)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    lessons,
    lessonPlfs,
    lessonExercises,
    studyCards,
    fsrsStates,
    reviewLogs,
    userHabitState,
    humorTips,
    b1PlusItems,
    dictionaryEntries,
    appMeta,
    lessonPlfsLessonId,
    lessonExercisesLessonOrder,
    studyCardsLessonId,
    fsrsStatesDueReps,
    reviewLogsReviewedAt,
    reviewLogsCardId,
    b1PlusItemsType,
    dictionaryEntriesCv,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lessons',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lesson_plfs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lessons',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lesson_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lessons',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('study_cards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lesson_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('study_cards', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'study_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fsrs_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'study_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_logs', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$LessonsTableCreateCompanionBuilder = LessonsCompanion Function({
  Value<int> id,
  required int moduleIndex,
  required int orderIndex,
  required String title,
  required String level,
  Value<String> nuancesJson,
  Value<String> grammarTextRu,
  Value<String> grammarTextCvJson,
  Value<bool> isCompleted,
});
typedef $$LessonsTableUpdateCompanionBuilder = LessonsCompanion Function({
  Value<int> id,
  Value<int> moduleIndex,
  Value<int> orderIndex,
  Value<String> title,
  Value<String> level,
  Value<String> nuancesJson,
  Value<String> grammarTextRu,
  Value<String> grammarTextCvJson,
  Value<bool> isCompleted,
});

final class $$LessonsTableReferences
    extends BaseReferences<_$AppDatabase, $LessonsTable, Lesson> {
  $$LessonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LessonPlfsTable, List<LessonPlf>>
  _lessonPlfsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lessonPlfs,
    aliasName: 'lessons__id__lesson_plfs__lesson_id',
  );

  $$LessonPlfsTableProcessedTableManager get lessonPlfsRefs {
    final manager = $$LessonPlfsTableTableManager(
      $_db,
      $_db.lessonPlfs,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lessonPlfsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LessonExercisesTable, List<LessonExercise>>
  _lessonExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lessonExercises,
    aliasName: 'lessons__id__lesson_exercises__lesson_id',
  );

  $$LessonExercisesTableProcessedTableManager get lessonExercisesRefs {
    final manager = $$LessonExercisesTableTableManager(
      $_db,
      $_db.lessonExercises,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _lessonExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudyCardsTable, List<StudyCard>>
  _studyCardsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studyCards,
    aliasName: 'lessons__id__study_cards__lesson_id',
  );

  $$StudyCardsTableProcessedTableManager get studyCardsRefs {
    final manager = $$StudyCardsTableTableManager(
      $_db,
      $_db.studyCards,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_studyCardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LessonsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moduleIndex => $composableBuilder(
    column: $table.moduleIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nuancesJson => $composableBuilder(
    column: $table.nuancesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grammarTextRu => $composableBuilder(
    column: $table.grammarTextRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grammarTextCvJson => $composableBuilder(
    column: $table.grammarTextCvJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> lessonPlfsRefs(
    Expression<bool> Function($$LessonPlfsTableFilterComposer f) f,
  ) {
    final $$LessonPlfsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonPlfs,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonPlfsTableFilterComposer(
            $db: $db,
            $table: $db.lessonPlfs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lessonExercisesRefs(
    Expression<bool> Function($$LessonExercisesTableFilterComposer f) f,
  ) {
    final $$LessonExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonExercises,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonExercisesTableFilterComposer(
            $db: $db,
            $table: $db.lessonExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studyCardsRefs(
    Expression<bool> Function($$StudyCardsTableFilterComposer f) f,
  ) {
    final $$StudyCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableFilterComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moduleIndex => $composableBuilder(
    column: $table.moduleIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nuancesJson => $composableBuilder(
    column: $table.nuancesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grammarTextRu => $composableBuilder(
    column: $table.grammarTextRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grammarTextCvJson => $composableBuilder(
    column: $table.grammarTextCvJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get moduleIndex => $composableBuilder(
    column: $table.moduleIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get nuancesJson => $composableBuilder(
    column: $table.nuancesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grammarTextRu => $composableBuilder(
    column: $table.grammarTextRu,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grammarTextCvJson => $composableBuilder(
    column: $table.grammarTextCvJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  Expression<T> lessonPlfsRefs<T extends Object>(
    Expression<T> Function($$LessonPlfsTableAnnotationComposer a) f,
  ) {
    final $$LessonPlfsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonPlfs,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonPlfsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessonPlfs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lessonExercisesRefs<T extends Object>(
    Expression<T> Function($$LessonExercisesTableAnnotationComposer a) f,
  ) {
    final $$LessonExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonExercises,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.lessonExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> studyCardsRefs<T extends Object>(
    Expression<T> Function($$StudyCardsTableAnnotationComposer a) f,
  ) {
    final $$StudyCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonsTable,
          Lesson,
          $$LessonsTableFilterComposer,
          $$LessonsTableOrderingComposer,
          $$LessonsTableAnnotationComposer,
          $$LessonsTableCreateCompanionBuilder,
          $$LessonsTableUpdateCompanionBuilder,
          (Lesson, $$LessonsTableReferences),
          Lesson,
          PrefetchHooks Function({
            bool lessonPlfsRefs,
            bool lessonExercisesRefs,
            bool studyCardsRefs,
          })
        > {
  $$LessonsTableTableManager(_$AppDatabase db, $LessonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> moduleIndex = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> nuancesJson = const Value.absent(),
                Value<String> grammarTextRu = const Value.absent(),
                Value<String> grammarTextCvJson = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
              }) => LessonsCompanion(
                id: id,
                moduleIndex: moduleIndex,
                orderIndex: orderIndex,
                title: title,
                level: level,
                nuancesJson: nuancesJson,
                grammarTextRu: grammarTextRu,
                grammarTextCvJson: grammarTextCvJson,
                isCompleted: isCompleted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int moduleIndex,
                required int orderIndex,
                required String title,
                required String level,
                Value<String> nuancesJson = const Value.absent(),
                Value<String> grammarTextRu = const Value.absent(),
                Value<String> grammarTextCvJson = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
              }) => LessonsCompanion.insert(
                id: id,
                moduleIndex: moduleIndex,
                orderIndex: orderIndex,
                title: title,
                level: level,
                nuancesJson: nuancesJson,
                grammarTextRu: grammarTextRu,
                grammarTextCvJson: grammarTextCvJson,
                isCompleted: isCompleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonsTable, Lesson>(table),
                  $$LessonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                lessonPlfsRefs = false,
                lessonExercisesRefs = false,
                studyCardsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lessonPlfsRefs) db.lessonPlfs,
                    if (lessonExercisesRefs) db.lessonExercises,
                    if (studyCardsRefs) db.studyCards,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lessonPlfsRefs)
                        await $_getPrefetchedDataByColumns<
                          Lesson,
                          $LessonsTable,
                          LessonPlf,
                          $LessonPlfsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._lessonPlfsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).lessonPlfsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (lessonExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Lesson,
                          $LessonsTable,
                          LessonExercise,
                          $LessonExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._lessonExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).lessonExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                      if (studyCardsRefs)
                        await $_getPrefetchedDataByColumns<
                          Lesson,
                          $LessonsTable,
                          StudyCard,
                          $StudyCardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LessonsTableReferences
                              ._studyCardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LessonsTableReferences(
                                db,
                                table,
                                p0,
                              ).studyCardsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lesson_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonsTable,
      Lesson,
      $$LessonsTableFilterComposer,
      $$LessonsTableOrderingComposer,
      $$LessonsTableAnnotationComposer,
      $$LessonsTableCreateCompanionBuilder,
      $$LessonsTableUpdateCompanionBuilder,
      (Lesson, $$LessonsTableReferences),
      Lesson,
      PrefetchHooks Function({
        bool lessonPlfsRefs,
        bool lessonExercisesRefs,
        bool studyCardsRefs,
      })
    >;
typedef $$LessonPlfsTableCreateCompanionBuilder = LessonPlfsCompanion Function({
  Value<int> id,
  required int lessonId,
  required String situationRu,
  required String formulaRu,
  required String formulaCv,
  required String exampleCv,
  required String exampleRu,
});
typedef $$LessonPlfsTableUpdateCompanionBuilder = LessonPlfsCompanion Function({
  Value<int> id,
  Value<int> lessonId,
  Value<String> situationRu,
  Value<String> formulaRu,
  Value<String> formulaCv,
  Value<String> exampleCv,
  Value<String> exampleRu,
});

final class $$LessonPlfsTableReferences
    extends BaseReferences<_$AppDatabase, $LessonPlfsTable, LessonPlf> {
  $$LessonPlfsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('lesson_plfs__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<int>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LessonPlfsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonPlfsTable> {
  $$LessonPlfsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get situationRu => $composableBuilder(
    column: $table.situationRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formulaRu => $composableBuilder(
    column: $table.formulaRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formulaCv => $composableBuilder(
    column: $table.formulaCv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleCv => $composableBuilder(
    column: $table.exampleCv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleRu => $composableBuilder(
    column: $table.exampleRu,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonPlfsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonPlfsTable> {
  $$LessonPlfsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get situationRu => $composableBuilder(
    column: $table.situationRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formulaRu => $composableBuilder(
    column: $table.formulaRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formulaCv => $composableBuilder(
    column: $table.formulaCv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleCv => $composableBuilder(
    column: $table.exampleCv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleRu => $composableBuilder(
    column: $table.exampleRu,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonPlfsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonPlfsTable> {
  $$LessonPlfsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get situationRu => $composableBuilder(
    column: $table.situationRu,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formulaRu =>
      $composableBuilder(column: $table.formulaRu, builder: (column) => column);

  GeneratedColumn<String> get formulaCv =>
      $composableBuilder(column: $table.formulaCv, builder: (column) => column);

  GeneratedColumn<String> get exampleCv =>
      $composableBuilder(column: $table.exampleCv, builder: (column) => column);

  GeneratedColumn<String> get exampleRu =>
      $composableBuilder(column: $table.exampleRu, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonPlfsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonPlfsTable,
          LessonPlf,
          $$LessonPlfsTableFilterComposer,
          $$LessonPlfsTableOrderingComposer,
          $$LessonPlfsTableAnnotationComposer,
          $$LessonPlfsTableCreateCompanionBuilder,
          $$LessonPlfsTableUpdateCompanionBuilder,
          (LessonPlf, $$LessonPlfsTableReferences),
          LessonPlf,
          PrefetchHooks Function({bool lessonId})
        > {
  $$LessonPlfsTableTableManager(_$AppDatabase db, $LessonPlfsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonPlfsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonPlfsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonPlfsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<String> situationRu = const Value.absent(),
                Value<String> formulaRu = const Value.absent(),
                Value<String> formulaCv = const Value.absent(),
                Value<String> exampleCv = const Value.absent(),
                Value<String> exampleRu = const Value.absent(),
              }) => LessonPlfsCompanion(
                id: id,
                lessonId: lessonId,
                situationRu: situationRu,
                formulaRu: formulaRu,
                formulaCv: formulaCv,
                exampleCv: exampleCv,
                exampleRu: exampleRu,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lessonId,
                required String situationRu,
                required String formulaRu,
                required String formulaCv,
                required String exampleCv,
                required String exampleRu,
              }) => LessonPlfsCompanion.insert(
                id: id,
                lessonId: lessonId,
                situationRu: situationRu,
                formulaRu: formulaRu,
                formulaCv: formulaCv,
                exampleCv: exampleCv,
                exampleRu: exampleRu,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonPlfsTable, LessonPlf>(table),
                  $$LessonPlfsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$LessonPlfsTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$LessonPlfsTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LessonPlfsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonPlfsTable,
      LessonPlf,
      $$LessonPlfsTableFilterComposer,
      $$LessonPlfsTableOrderingComposer,
      $$LessonPlfsTableAnnotationComposer,
      $$LessonPlfsTableCreateCompanionBuilder,
      $$LessonPlfsTableUpdateCompanionBuilder,
      (LessonPlf, $$LessonPlfsTableReferences),
      LessonPlf,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$LessonExercisesTableCreateCompanionBuilder =
    LessonExercisesCompanion Function({
      Value<int> id,
      required int lessonId,
      required ExerciseType type,
      Value<Polarity?> polarity,
      required String promptRu,
      required String answerCv,
      required int orderIndex,
      Value<String?> sourceKey,
    });
typedef $$LessonExercisesTableUpdateCompanionBuilder =
    LessonExercisesCompanion Function({
      Value<int> id,
      Value<int> lessonId,
      Value<ExerciseType> type,
      Value<Polarity?> polarity,
      Value<String> promptRu,
      Value<String> answerCv,
      Value<int> orderIndex,
      Value<String?> sourceKey,
    });

final class $$LessonExercisesTableReferences
    extends
        BaseReferences<_$AppDatabase, $LessonExercisesTable, LessonExercise> {
  $$LessonExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('lesson_exercises__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<int>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StudyCardsTable, List<StudyCard>>
  _studyCardsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.studyCards,
    aliasName: 'lesson_exercises__id__study_cards__exercise_id',
  );

  $$StudyCardsTableProcessedTableManager get studyCardsRefs {
    final manager = $$StudyCardsTableTableManager(
      $_db,
      $_db.studyCards,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_studyCardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LessonExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $LessonExercisesTable> {
  $$LessonExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExerciseType, ExerciseType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Polarity?, Polarity, String> get polarity =>
      $composableBuilder(
        column: $table.polarity,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get promptRu => $composableBuilder(
    column: $table.promptRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerCv => $composableBuilder(
    column: $table.answerCv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> studyCardsRefs(
    Expression<bool> Function($$StudyCardsTableFilterComposer f) f,
  ) {
    final $$StudyCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableFilterComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonExercisesTable> {
  $$LessonExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polarity => $composableBuilder(
    column: $table.polarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptRu => $composableBuilder(
    column: $table.promptRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerCv => $composableBuilder(
    column: $table.answerCv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonExercisesTable> {
  $$LessonExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ExerciseType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Polarity?, String> get polarity =>
      $composableBuilder(column: $table.polarity, builder: (column) => column);

  GeneratedColumn<String> get promptRu =>
      $composableBuilder(column: $table.promptRu, builder: (column) => column);

  GeneratedColumn<String> get answerCv =>
      $composableBuilder(column: $table.answerCv, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> studyCardsRefs<T extends Object>(
    Expression<T> Function($$StudyCardsTableAnnotationComposer a) f,
  ) {
    final $$StudyCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonExercisesTable,
          LessonExercise,
          $$LessonExercisesTableFilterComposer,
          $$LessonExercisesTableOrderingComposer,
          $$LessonExercisesTableAnnotationComposer,
          $$LessonExercisesTableCreateCompanionBuilder,
          $$LessonExercisesTableUpdateCompanionBuilder,
          (LessonExercise, $$LessonExercisesTableReferences),
          LessonExercise,
          PrefetchHooks Function({bool lessonId, bool studyCardsRefs})
        > {
  $$LessonExercisesTableTableManager(
    _$AppDatabase db,
    $LessonExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<ExerciseType> type = const Value.absent(),
                Value<Polarity?> polarity = const Value.absent(),
                Value<String> promptRu = const Value.absent(),
                Value<String> answerCv = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String?> sourceKey = const Value.absent(),
              }) => LessonExercisesCompanion(
                id: id,
                lessonId: lessonId,
                type: type,
                polarity: polarity,
                promptRu: promptRu,
                answerCv: answerCv,
                orderIndex: orderIndex,
                sourceKey: sourceKey,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lessonId,
                required ExerciseType type,
                Value<Polarity?> polarity = const Value.absent(),
                required String promptRu,
                required String answerCv,
                required int orderIndex,
                Value<String?> sourceKey = const Value.absent(),
              }) => LessonExercisesCompanion.insert(
                id: id,
                lessonId: lessonId,
                type: type,
                polarity: polarity,
                promptRu: promptRu,
                answerCv: answerCv,
                orderIndex: orderIndex,
                sourceKey: sourceKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonExercisesTable, LessonExercise>(table),
                  $$LessonExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false, studyCardsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (studyCardsRefs) db.studyCards],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$LessonExercisesTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$LessonExercisesTableReferences
                            ._lessonIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (studyCardsRefs)
                    await $_getPrefetchedDataByColumns<
                      LessonExercise,
                      $LessonExercisesTable,
                      StudyCard,
                      $StudyCardsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LessonExercisesTableReferences
                          ._studyCardsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LessonExercisesTableReferences(
                            db,
                            table,
                            p0,
                          ).studyCardsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'exercise_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LessonExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonExercisesTable,
      LessonExercise,
      $$LessonExercisesTableFilterComposer,
      $$LessonExercisesTableOrderingComposer,
      $$LessonExercisesTableAnnotationComposer,
      $$LessonExercisesTableCreateCompanionBuilder,
      $$LessonExercisesTableUpdateCompanionBuilder,
      (LessonExercise, $$LessonExercisesTableReferences),
      LessonExercise,
      PrefetchHooks Function({bool lessonId, bool studyCardsRefs})
    >;
typedef $$StudyCardsTableCreateCompanionBuilder = StudyCardsCompanion Function({
  Value<int> id,
  required int lessonId,
  Value<int?> exerciseId,
  required String frontRu,
  required String backCv,
  Value<String?> hintJson,
  Value<String?> audioKey,
  Value<String?> sourceKey,
});
typedef $$StudyCardsTableUpdateCompanionBuilder = StudyCardsCompanion Function({
  Value<int> id,
  Value<int> lessonId,
  Value<int?> exerciseId,
  Value<String> frontRu,
  Value<String> backCv,
  Value<String?> hintJson,
  Value<String?> audioKey,
  Value<String?> sourceKey,
});

final class $$StudyCardsTableReferences
    extends BaseReferences<_$AppDatabase, $StudyCardsTable, StudyCard> {
  $$StudyCardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('study_cards__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<int>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LessonExercisesTable _exerciseIdTable(_$AppDatabase db) => db
      .lessonExercises
      .createAlias('study_cards__exercise_id__lesson_exercises__id');

  $$LessonExercisesTableProcessedTableManager? get exerciseId {
    final $_column = $_itemColumn<int>('exercise_id');
    if ($_column == null) return null;
    final manager = $$LessonExercisesTableTableManager(
      $_db,
      $_db.lessonExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FsrsStatesTable, List<FsrsStateRow>>
  _fsrsStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fsrsStates,
    aliasName: 'study_cards__id__fsrs_states__card_id',
  );

  $$FsrsStatesTableProcessedTableManager get fsrsStatesRefs {
    final manager = $$FsrsStatesTableTableManager(
      $_db,
      $_db.fsrsStates,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_fsrsStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReviewLogsTable, List<ReviewLogRow>>
  _reviewLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewLogs,
    aliasName: 'study_cards__id__review_logs__card_id',
  );

  $$ReviewLogsTableProcessedTableManager get reviewLogsRefs {
    final manager = $$ReviewLogsTableTableManager(
      $_db,
      $_db.reviewLogs,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StudyCardsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyCardsTable> {
  $$StudyCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frontRu => $composableBuilder(
    column: $table.frontRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backCv => $composableBuilder(
    column: $table.backCv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hintJson => $composableBuilder(
    column: $table.hintJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioKey => $composableBuilder(
    column: $table.audioKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LessonExercisesTableFilterComposer get exerciseId {
    final $$LessonExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.lessonExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonExercisesTableFilterComposer(
            $db: $db,
            $table: $db.lessonExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> fsrsStatesRefs(
    Expression<bool> Function($$FsrsStatesTableFilterComposer f) f,
  ) {
    final $$FsrsStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fsrsStates,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FsrsStatesTableFilterComposer(
            $db: $db,
            $table: $db.fsrsStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reviewLogsRefs(
    Expression<bool> Function($$ReviewLogsTableFilterComposer f) f,
  ) {
    final $$ReviewLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableFilterComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StudyCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyCardsTable> {
  $$StudyCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frontRu => $composableBuilder(
    column: $table.frontRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backCv => $composableBuilder(
    column: $table.backCv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hintJson => $composableBuilder(
    column: $table.hintJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioKey => $composableBuilder(
    column: $table.audioKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LessonExercisesTableOrderingComposer get exerciseId {
    final $$LessonExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.lessonExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.lessonExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudyCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyCardsTable> {
  $$StudyCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get frontRu =>
      $composableBuilder(column: $table.frontRu, builder: (column) => column);

  GeneratedColumn<String> get backCv =>
      $composableBuilder(column: $table.backCv, builder: (column) => column);

  GeneratedColumn<String> get hintJson =>
      $composableBuilder(column: $table.hintJson, builder: (column) => column);

  GeneratedColumn<String> get audioKey =>
      $composableBuilder(column: $table.audioKey, builder: (column) => column);

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LessonExercisesTableAnnotationComposer get exerciseId {
    final $$LessonExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.lessonExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.lessonExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> fsrsStatesRefs<T extends Object>(
    Expression<T> Function($$FsrsStatesTableAnnotationComposer a) f,
  ) {
    final $$FsrsStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fsrsStates,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FsrsStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.fsrsStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reviewLogsRefs<T extends Object>(
    Expression<T> Function($$ReviewLogsTableAnnotationComposer a) f,
  ) {
    final $$ReviewLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StudyCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyCardsTable,
          StudyCard,
          $$StudyCardsTableFilterComposer,
          $$StudyCardsTableOrderingComposer,
          $$StudyCardsTableAnnotationComposer,
          $$StudyCardsTableCreateCompanionBuilder,
          $$StudyCardsTableUpdateCompanionBuilder,
          (StudyCard, $$StudyCardsTableReferences),
          StudyCard,
          PrefetchHooks Function({
            bool lessonId,
            bool exerciseId,
            bool fsrsStatesRefs,
            bool reviewLogsRefs,
          })
        > {
  $$StudyCardsTableTableManager(_$AppDatabase db, $StudyCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<int?> exerciseId = const Value.absent(),
                Value<String> frontRu = const Value.absent(),
                Value<String> backCv = const Value.absent(),
                Value<String?> hintJson = const Value.absent(),
                Value<String?> audioKey = const Value.absent(),
                Value<String?> sourceKey = const Value.absent(),
              }) => StudyCardsCompanion(
                id: id,
                lessonId: lessonId,
                exerciseId: exerciseId,
                frontRu: frontRu,
                backCv: backCv,
                hintJson: hintJson,
                audioKey: audioKey,
                sourceKey: sourceKey,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lessonId,
                Value<int?> exerciseId = const Value.absent(),
                required String frontRu,
                required String backCv,
                Value<String?> hintJson = const Value.absent(),
                Value<String?> audioKey = const Value.absent(),
                Value<String?> sourceKey = const Value.absent(),
              }) => StudyCardsCompanion.insert(
                id: id,
                lessonId: lessonId,
                exerciseId: exerciseId,
                frontRu: frontRu,
                backCv: backCv,
                hintJson: hintJson,
                audioKey: audioKey,
                sourceKey: sourceKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudyCardsTable, StudyCard>(table),
                  $$StudyCardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                lessonId = false,
                exerciseId = false,
                fsrsStatesRefs = false,
                reviewLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fsrsStatesRefs) db.fsrsStates,
                    if (reviewLogsRefs) db.reviewLogs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (lessonId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.lessonId,
                            referencedTable: $$StudyCardsTableReferences
                                ._lessonIdTable(db),
                            referencedColumn: $$StudyCardsTableReferences
                                ._lessonIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseId,
                            referencedTable: $$StudyCardsTableReferences
                                ._exerciseIdTable(db),
                            referencedColumn: $$StudyCardsTableReferences
                                ._exerciseIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fsrsStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          StudyCard,
                          $StudyCardsTable,
                          FsrsStateRow,
                          $FsrsStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudyCardsTableReferences
                              ._fsrsStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudyCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).fsrsStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (reviewLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          StudyCard,
                          $StudyCardsTable,
                          ReviewLogRow,
                          $ReviewLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StudyCardsTableReferences
                              ._reviewLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StudyCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StudyCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyCardsTable,
      StudyCard,
      $$StudyCardsTableFilterComposer,
      $$StudyCardsTableOrderingComposer,
      $$StudyCardsTableAnnotationComposer,
      $$StudyCardsTableCreateCompanionBuilder,
      $$StudyCardsTableUpdateCompanionBuilder,
      (StudyCard, $$StudyCardsTableReferences),
      StudyCard,
      PrefetchHooks Function({
        bool lessonId,
        bool exerciseId,
        bool fsrsStatesRefs,
        bool reviewLogsRefs,
      })
    >;
typedef $$FsrsStatesTableCreateCompanionBuilder = FsrsStatesCompanion Function({
  Value<int> cardId,
  required CardState state,
  Value<int?> step,
  Value<double?> stability,
  Value<double?> difficulty,
  required DateTime dueUtc,
  Value<DateTime?> lastReviewUtc,
  Value<int> reps,
  Value<int> lapses,
});
typedef $$FsrsStatesTableUpdateCompanionBuilder = FsrsStatesCompanion Function({
  Value<int> cardId,
  Value<CardState> state,
  Value<int?> step,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<DateTime> dueUtc,
  Value<DateTime?> lastReviewUtc,
  Value<int> reps,
  Value<int> lapses,
});

final class $$FsrsStatesTableReferences
    extends BaseReferences<_$AppDatabase, $FsrsStatesTable, FsrsStateRow> {
  $$FsrsStatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StudyCardsTable _cardIdTable(_$AppDatabase db) =>
      db.studyCards.createAlias('fsrs_states__card_id__study_cards__id');

  $$StudyCardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$StudyCardsTableTableManager(
      $_db,
      $_db.studyCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FsrsStatesTableFilterComposer
    extends Composer<_$AppDatabase, $FsrsStatesTable> {
  $$FsrsStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<CardState, CardState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueUtc => $composableBuilder(
    column: $table.dueUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewUtc => $composableBuilder(
    column: $table.lastReviewUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  $$StudyCardsTableFilterComposer get cardId {
    final $$StudyCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableFilterComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FsrsStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $FsrsStatesTable> {
  $$FsrsStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueUtc => $composableBuilder(
    column: $table.dueUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewUtc => $composableBuilder(
    column: $table.lastReviewUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudyCardsTableOrderingComposer get cardId {
    final $$StudyCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableOrderingComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FsrsStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FsrsStatesTable> {
  $$FsrsStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<CardState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueUtc =>
      $composableBuilder(column: $table.dueUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewUtc => $composableBuilder(
    column: $table.lastReviewUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  $$StudyCardsTableAnnotationComposer get cardId {
    final $$StudyCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FsrsStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FsrsStatesTable,
          FsrsStateRow,
          $$FsrsStatesTableFilterComposer,
          $$FsrsStatesTableOrderingComposer,
          $$FsrsStatesTableAnnotationComposer,
          $$FsrsStatesTableCreateCompanionBuilder,
          $$FsrsStatesTableUpdateCompanionBuilder,
          (FsrsStateRow, $$FsrsStatesTableReferences),
          FsrsStateRow,
          PrefetchHooks Function({bool cardId})
        > {
  $$FsrsStatesTableTableManager(_$AppDatabase db, $FsrsStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FsrsStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FsrsStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FsrsStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> cardId = const Value.absent(),
                Value<CardState> state = const Value.absent(),
                Value<int?> step = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<DateTime> dueUtc = const Value.absent(),
                Value<DateTime?> lastReviewUtc = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
              }) => FsrsStatesCompanion(
                cardId: cardId,
                state: state,
                step: step,
                stability: stability,
                difficulty: difficulty,
                dueUtc: dueUtc,
                lastReviewUtc: lastReviewUtc,
                reps: reps,
                lapses: lapses,
              ),
          createCompanionCallback:
              ({
                Value<int> cardId = const Value.absent(),
                required CardState state,
                Value<int?> step = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                required DateTime dueUtc,
                Value<DateTime?> lastReviewUtc = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
              }) => FsrsStatesCompanion.insert(
                cardId: cardId,
                state: state,
                step: step,
                stability: stability,
                difficulty: difficulty,
                dueUtc: dueUtc,
                lastReviewUtc: lastReviewUtc,
                reps: reps,
                lapses: lapses,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FsrsStatesTable, FsrsStateRow>(table),
                  $$FsrsStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$FsrsStatesTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$FsrsStatesTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FsrsStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FsrsStatesTable,
      FsrsStateRow,
      $$FsrsStatesTableFilterComposer,
      $$FsrsStatesTableOrderingComposer,
      $$FsrsStatesTableAnnotationComposer,
      $$FsrsStatesTableCreateCompanionBuilder,
      $$FsrsStatesTableUpdateCompanionBuilder,
      (FsrsStateRow, $$FsrsStatesTableReferences),
      FsrsStateRow,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  Value<int> id,
  required int cardId,
  required int rating,
  required DateTime reviewedAtUtc,
  Value<int?> elapsedMs,
  required InputMode inputMode,
  Value<double?> cerScore,
  Value<String?> prevSnapshotJson,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<int> id,
  Value<int> cardId,
  Value<int> rating,
  Value<DateTime> reviewedAtUtc,
  Value<int?> elapsedMs,
  Value<InputMode> inputMode,
  Value<double?> cerScore,
  Value<String?> prevSnapshotJson,
});

final class $$ReviewLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow> {
  $$ReviewLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StudyCardsTable _cardIdTable(_$AppDatabase db) =>
      db.studyCards.createAlias('review_logs__card_id__study_cards__id');

  $$StudyCardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$StudyCardsTableTableManager(
      $_db,
      $_db.studyCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAtUtc => $composableBuilder(
    column: $table.reviewedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<InputMode, InputMode, String> get inputMode =>
      $composableBuilder(
        column: $table.inputMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get cerScore => $composableBuilder(
    column: $table.cerScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prevSnapshotJson => $composableBuilder(
    column: $table.prevSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  $$StudyCardsTableFilterComposer get cardId {
    final $$StudyCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableFilterComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAtUtc => $composableBuilder(
    column: $table.reviewedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputMode => $composableBuilder(
    column: $table.inputMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cerScore => $composableBuilder(
    column: $table.cerScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prevSnapshotJson => $composableBuilder(
    column: $table.prevSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$StudyCardsTableOrderingComposer get cardId {
    final $$StudyCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableOrderingComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAtUtc => $composableBuilder(
    column: $table.reviewedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InputMode, String> get inputMode =>
      $composableBuilder(column: $table.inputMode, builder: (column) => column);

  GeneratedColumn<double> get cerScore =>
      $composableBuilder(column: $table.cerScore, builder: (column) => column);

  GeneratedColumn<String> get prevSnapshotJson => $composableBuilder(
    column: $table.prevSnapshotJson,
    builder: (column) => column,
  );

  $$StudyCardsTableAnnotationComposer get cardId {
    final $$StudyCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.studyCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.studyCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogsTable,
          ReviewLogRow,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (ReviewLogRow, $$ReviewLogsTableReferences),
          ReviewLogRow,
          PrefetchHooks Function({bool cardId})
        > {
  $$ReviewLogsTableTableManager(_$AppDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<DateTime> reviewedAtUtc = const Value.absent(),
                Value<int?> elapsedMs = const Value.absent(),
                Value<InputMode> inputMode = const Value.absent(),
                Value<double?> cerScore = const Value.absent(),
                Value<String?> prevSnapshotJson = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                cardId: cardId,
                rating: rating,
                reviewedAtUtc: reviewedAtUtc,
                elapsedMs: elapsedMs,
                inputMode: inputMode,
                cerScore: cerScore,
                prevSnapshotJson: prevSnapshotJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                required int rating,
                required DateTime reviewedAtUtc,
                Value<int?> elapsedMs = const Value.absent(),
                required InputMode inputMode,
                Value<double?> cerScore = const Value.absent(),
                Value<String?> prevSnapshotJson = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                cardId: cardId,
                rating: rating,
                reviewedAtUtc: reviewedAtUtc,
                elapsedMs: elapsedMs,
                inputMode: inputMode,
                cerScore: cerScore,
                prevSnapshotJson: prevSnapshotJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLogRow>(table),
                  $$ReviewLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$ReviewLogsTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$ReviewLogsTableReferences
                            ._cardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogsTable,
      ReviewLogRow,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (ReviewLogRow, $$ReviewLogsTableReferences),
      ReviewLogRow,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$UserHabitStateTableCreateCompanionBuilder =
    UserHabitStateCompanion Function({
      Value<int> id,
      Value<int> dailyGoalCards,
      Value<int> easyStreakDays,
      Value<int> currentStreakDays,
      Value<int> freezeTokens,
      Value<DateTime?> lastActiveDate,
      Value<int> tiredModeUsedCount,
    });
typedef $$UserHabitStateTableUpdateCompanionBuilder =
    UserHabitStateCompanion Function({
      Value<int> id,
      Value<int> dailyGoalCards,
      Value<int> easyStreakDays,
      Value<int> currentStreakDays,
      Value<int> freezeTokens,
      Value<DateTime?> lastActiveDate,
      Value<int> tiredModeUsedCount,
    });

class $$UserHabitStateTableFilterComposer
    extends Composer<_$AppDatabase, $UserHabitStateTable> {
  $$UserHabitStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyGoalCards => $composableBuilder(
    column: $table.dailyGoalCards,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get easyStreakDays => $composableBuilder(
    column: $table.easyStreakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStreakDays => $composableBuilder(
    column: $table.currentStreakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get freezeTokens => $composableBuilder(
    column: $table.freezeTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tiredModeUsedCount => $composableBuilder(
    column: $table.tiredModeUsedCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserHabitStateTableOrderingComposer
    extends Composer<_$AppDatabase, $UserHabitStateTable> {
  $$UserHabitStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyGoalCards => $composableBuilder(
    column: $table.dailyGoalCards,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get easyStreakDays => $composableBuilder(
    column: $table.easyStreakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStreakDays => $composableBuilder(
    column: $table.currentStreakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get freezeTokens => $composableBuilder(
    column: $table.freezeTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tiredModeUsedCount => $composableBuilder(
    column: $table.tiredModeUsedCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserHabitStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserHabitStateTable> {
  $$UserHabitStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dailyGoalCards => $composableBuilder(
    column: $table.dailyGoalCards,
    builder: (column) => column,
  );

  GeneratedColumn<int> get easyStreakDays => $composableBuilder(
    column: $table.easyStreakDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentStreakDays => $composableBuilder(
    column: $table.currentStreakDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get freezeTokens => $composableBuilder(
    column: $table.freezeTokens,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tiredModeUsedCount => $composableBuilder(
    column: $table.tiredModeUsedCount,
    builder: (column) => column,
  );
}

class $$UserHabitStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserHabitStateTable,
          UserHabitRow,
          $$UserHabitStateTableFilterComposer,
          $$UserHabitStateTableOrderingComposer,
          $$UserHabitStateTableAnnotationComposer,
          $$UserHabitStateTableCreateCompanionBuilder,
          $$UserHabitStateTableUpdateCompanionBuilder,
          (
            UserHabitRow,
            BaseReferences<_$AppDatabase, $UserHabitStateTable, UserHabitRow>,
          ),
          UserHabitRow,
          PrefetchHooks Function()
        > {
  $$UserHabitStateTableTableManager(
    _$AppDatabase db,
    $UserHabitStateTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserHabitStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserHabitStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserHabitStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dailyGoalCards = const Value.absent(),
                Value<int> easyStreakDays = const Value.absent(),
                Value<int> currentStreakDays = const Value.absent(),
                Value<int> freezeTokens = const Value.absent(),
                Value<DateTime?> lastActiveDate = const Value.absent(),
                Value<int> tiredModeUsedCount = const Value.absent(),
              }) => UserHabitStateCompanion(
                id: id,
                dailyGoalCards: dailyGoalCards,
                easyStreakDays: easyStreakDays,
                currentStreakDays: currentStreakDays,
                freezeTokens: freezeTokens,
                lastActiveDate: lastActiveDate,
                tiredModeUsedCount: tiredModeUsedCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dailyGoalCards = const Value.absent(),
                Value<int> easyStreakDays = const Value.absent(),
                Value<int> currentStreakDays = const Value.absent(),
                Value<int> freezeTokens = const Value.absent(),
                Value<DateTime?> lastActiveDate = const Value.absent(),
                Value<int> tiredModeUsedCount = const Value.absent(),
              }) => UserHabitStateCompanion.insert(
                id: id,
                dailyGoalCards: dailyGoalCards,
                easyStreakDays: easyStreakDays,
                currentStreakDays: currentStreakDays,
                freezeTokens: freezeTokens,
                lastActiveDate: lastActiveDate,
                tiredModeUsedCount: tiredModeUsedCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserHabitStateTable, UserHabitRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserHabitStateTable,
                    UserHabitRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserHabitStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserHabitStateTable,
      UserHabitRow,
      $$UserHabitStateTableFilterComposer,
      $$UserHabitStateTableOrderingComposer,
      $$UserHabitStateTableAnnotationComposer,
      $$UserHabitStateTableCreateCompanionBuilder,
      $$UserHabitStateTableUpdateCompanionBuilder,
      (
        UserHabitRow,
        BaseReferences<_$AppDatabase, $UserHabitStateTable, UserHabitRow>,
      ),
      UserHabitRow,
      PrefetchHooks Function()
    >;
typedef $$HumorTipsTableCreateCompanionBuilder = HumorTipsCompanion Function({
  Value<int> id,
  required String category,
  required String jokeText,
  required String techniqueTag,
  Value<int> shownCount,
  Value<DateTime?> lastShownUtc,
});
typedef $$HumorTipsTableUpdateCompanionBuilder = HumorTipsCompanion Function({
  Value<int> id,
  Value<String> category,
  Value<String> jokeText,
  Value<String> techniqueTag,
  Value<int> shownCount,
  Value<DateTime?> lastShownUtc,
});

class $$HumorTipsTableFilterComposer
    extends Composer<_$AppDatabase, $HumorTipsTable> {
  $$HumorTipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jokeText => $composableBuilder(
    column: $table.jokeText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get techniqueTag => $composableBuilder(
    column: $table.techniqueTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shownCount => $composableBuilder(
    column: $table.shownCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastShownUtc => $composableBuilder(
    column: $table.lastShownUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HumorTipsTableOrderingComposer
    extends Composer<_$AppDatabase, $HumorTipsTable> {
  $$HumorTipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jokeText => $composableBuilder(
    column: $table.jokeText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get techniqueTag => $composableBuilder(
    column: $table.techniqueTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shownCount => $composableBuilder(
    column: $table.shownCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastShownUtc => $composableBuilder(
    column: $table.lastShownUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HumorTipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HumorTipsTable> {
  $$HumorTipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get jokeText =>
      $composableBuilder(column: $table.jokeText, builder: (column) => column);

  GeneratedColumn<String> get techniqueTag => $composableBuilder(
    column: $table.techniqueTag,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shownCount => $composableBuilder(
    column: $table.shownCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastShownUtc => $composableBuilder(
    column: $table.lastShownUtc,
    builder: (column) => column,
  );
}

class $$HumorTipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HumorTipsTable,
          HumorTip,
          $$HumorTipsTableFilterComposer,
          $$HumorTipsTableOrderingComposer,
          $$HumorTipsTableAnnotationComposer,
          $$HumorTipsTableCreateCompanionBuilder,
          $$HumorTipsTableUpdateCompanionBuilder,
          (HumorTip, BaseReferences<_$AppDatabase, $HumorTipsTable, HumorTip>),
          HumorTip,
          PrefetchHooks Function()
        > {
  $$HumorTipsTableTableManager(_$AppDatabase db, $HumorTipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HumorTipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HumorTipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HumorTipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> jokeText = const Value.absent(),
                Value<String> techniqueTag = const Value.absent(),
                Value<int> shownCount = const Value.absent(),
                Value<DateTime?> lastShownUtc = const Value.absent(),
              }) => HumorTipsCompanion(
                id: id,
                category: category,
                jokeText: jokeText,
                techniqueTag: techniqueTag,
                shownCount: shownCount,
                lastShownUtc: lastShownUtc,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String category,
                required String jokeText,
                required String techniqueTag,
                Value<int> shownCount = const Value.absent(),
                Value<DateTime?> lastShownUtc = const Value.absent(),
              }) => HumorTipsCompanion.insert(
                id: id,
                category: category,
                jokeText: jokeText,
                techniqueTag: techniqueTag,
                shownCount: shownCount,
                lastShownUtc: lastShownUtc,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HumorTipsTable, HumorTip>(table),
                  BaseReferences<_$AppDatabase, $HumorTipsTable, HumorTip>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HumorTipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HumorTipsTable,
      HumorTip,
      $$HumorTipsTableFilterComposer,
      $$HumorTipsTableOrderingComposer,
      $$HumorTipsTableAnnotationComposer,
      $$HumorTipsTableCreateCompanionBuilder,
      $$HumorTipsTableUpdateCompanionBuilder,
      (HumorTip, BaseReferences<_$AppDatabase, $HumorTipsTable, HumorTip>),
      HumorTip,
      PrefetchHooks Function()
    >;
typedef $$B1PlusItemsTableCreateCompanionBuilder =
    B1PlusItemsCompanion Function({
      Value<int> id,
      required B1PlusContentType type,
      required String title,
      Value<String> level,
      required String bodyCv,
      Value<String> translationRu,
      Value<String?> audioKey,
      Value<String> metadataJson,
      Value<int> orderIndex,
      Value<bool> isCompleted,
    });
typedef $$B1PlusItemsTableUpdateCompanionBuilder =
    B1PlusItemsCompanion Function({
      Value<int> id,
      Value<B1PlusContentType> type,
      Value<String> title,
      Value<String> level,
      Value<String> bodyCv,
      Value<String> translationRu,
      Value<String?> audioKey,
      Value<String> metadataJson,
      Value<int> orderIndex,
      Value<bool> isCompleted,
    });

class $$B1PlusItemsTableFilterComposer
    extends Composer<_$AppDatabase, $B1PlusItemsTable> {
  $$B1PlusItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<B1PlusContentType, B1PlusContentType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyCv => $composableBuilder(
    column: $table.bodyCv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationRu => $composableBuilder(
    column: $table.translationRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioKey => $composableBuilder(
    column: $table.audioKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$B1PlusItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $B1PlusItemsTable> {
  $$B1PlusItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyCv => $composableBuilder(
    column: $table.bodyCv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationRu => $composableBuilder(
    column: $table.translationRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioKey => $composableBuilder(
    column: $table.audioKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$B1PlusItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $B1PlusItemsTable> {
  $$B1PlusItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<B1PlusContentType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get bodyCv =>
      $composableBuilder(column: $table.bodyCv, builder: (column) => column);

  GeneratedColumn<String> get translationRu => $composableBuilder(
    column: $table.translationRu,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioKey =>
      $composableBuilder(column: $table.audioKey, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );
}

class $$B1PlusItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $B1PlusItemsTable,
          B1PlusItem,
          $$B1PlusItemsTableFilterComposer,
          $$B1PlusItemsTableOrderingComposer,
          $$B1PlusItemsTableAnnotationComposer,
          $$B1PlusItemsTableCreateCompanionBuilder,
          $$B1PlusItemsTableUpdateCompanionBuilder,
          (
            B1PlusItem,
            BaseReferences<_$AppDatabase, $B1PlusItemsTable, B1PlusItem>,
          ),
          B1PlusItem,
          PrefetchHooks Function()
        > {
  $$B1PlusItemsTableTableManager(_$AppDatabase db, $B1PlusItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$B1PlusItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$B1PlusItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$B1PlusItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<B1PlusContentType> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> bodyCv = const Value.absent(),
                Value<String> translationRu = const Value.absent(),
                Value<String?> audioKey = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
              }) => B1PlusItemsCompanion(
                id: id,
                type: type,
                title: title,
                level: level,
                bodyCv: bodyCv,
                translationRu: translationRu,
                audioKey: audioKey,
                metadataJson: metadataJson,
                orderIndex: orderIndex,
                isCompleted: isCompleted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required B1PlusContentType type,
                required String title,
                Value<String> level = const Value.absent(),
                required String bodyCv,
                Value<String> translationRu = const Value.absent(),
                Value<String?> audioKey = const Value.absent(),
                Value<String> metadataJson = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
              }) => B1PlusItemsCompanion.insert(
                id: id,
                type: type,
                title: title,
                level: level,
                bodyCv: bodyCv,
                translationRu: translationRu,
                audioKey: audioKey,
                metadataJson: metadataJson,
                orderIndex: orderIndex,
                isCompleted: isCompleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$B1PlusItemsTable, B1PlusItem>(table),
                  BaseReferences<_$AppDatabase, $B1PlusItemsTable, B1PlusItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$B1PlusItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $B1PlusItemsTable,
      B1PlusItem,
      $$B1PlusItemsTableFilterComposer,
      $$B1PlusItemsTableOrderingComposer,
      $$B1PlusItemsTableAnnotationComposer,
      $$B1PlusItemsTableCreateCompanionBuilder,
      $$B1PlusItemsTableUpdateCompanionBuilder,
      (
        B1PlusItem,
        BaseReferences<_$AppDatabase, $B1PlusItemsTable, B1PlusItem>,
      ),
      B1PlusItem,
      PrefetchHooks Function()
    >;
typedef $$DictionaryEntriesTableCreateCompanionBuilder =
    DictionaryEntriesCompanion Function({
      Value<int> id,
      required String lemmaCv,
      required String translationRu,
      Value<String?> partOfSpeech,
      Value<String?> exampleCv,
    });
typedef $$DictionaryEntriesTableUpdateCompanionBuilder =
    DictionaryEntriesCompanion Function({
      Value<int> id,
      Value<String> lemmaCv,
      Value<String> translationRu,
      Value<String?> partOfSpeech,
      Value<String?> exampleCv,
    });

class $$DictionaryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DictionaryEntriesTable> {
  $$DictionaryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lemmaCv => $composableBuilder(
    column: $table.lemmaCv,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationRu => $composableBuilder(
    column: $table.translationRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleCv => $composableBuilder(
    column: $table.exampleCv,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DictionaryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DictionaryEntriesTable> {
  $$DictionaryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lemmaCv => $composableBuilder(
    column: $table.lemmaCv,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationRu => $composableBuilder(
    column: $table.translationRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleCv => $composableBuilder(
    column: $table.exampleCv,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DictionaryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictionaryEntriesTable> {
  $$DictionaryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lemmaCv =>
      $composableBuilder(column: $table.lemmaCv, builder: (column) => column);

  GeneratedColumn<String> get translationRu => $composableBuilder(
    column: $table.translationRu,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleCv =>
      $composableBuilder(column: $table.exampleCv, builder: (column) => column);
}

class $$DictionaryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictionaryEntriesTable,
          DictionaryEntry,
          $$DictionaryEntriesTableFilterComposer,
          $$DictionaryEntriesTableOrderingComposer,
          $$DictionaryEntriesTableAnnotationComposer,
          $$DictionaryEntriesTableCreateCompanionBuilder,
          $$DictionaryEntriesTableUpdateCompanionBuilder,
          (
            DictionaryEntry,
            BaseReferences<
              _$AppDatabase,
              $DictionaryEntriesTable,
              DictionaryEntry
            >,
          ),
          DictionaryEntry,
          PrefetchHooks Function()
        > {
  $$DictionaryEntriesTableTableManager(
    _$AppDatabase db,
    $DictionaryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictionaryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictionaryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictionaryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> lemmaCv = const Value.absent(),
                Value<String> translationRu = const Value.absent(),
                Value<String?> partOfSpeech = const Value.absent(),
                Value<String?> exampleCv = const Value.absent(),
              }) => DictionaryEntriesCompanion(
                id: id,
                lemmaCv: lemmaCv,
                translationRu: translationRu,
                partOfSpeech: partOfSpeech,
                exampleCv: exampleCv,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String lemmaCv,
                required String translationRu,
                Value<String?> partOfSpeech = const Value.absent(),
                Value<String?> exampleCv = const Value.absent(),
              }) => DictionaryEntriesCompanion.insert(
                id: id,
                lemmaCv: lemmaCv,
                translationRu: translationRu,
                partOfSpeech: partOfSpeech,
                exampleCv: exampleCv,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DictionaryEntriesTable, DictionaryEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DictionaryEntriesTable,
                    DictionaryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DictionaryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictionaryEntriesTable,
      DictionaryEntry,
      $$DictionaryEntriesTableFilterComposer,
      $$DictionaryEntriesTableOrderingComposer,
      $$DictionaryEntriesTableAnnotationComposer,
      $$DictionaryEntriesTableCreateCompanionBuilder,
      $$DictionaryEntriesTableUpdateCompanionBuilder,
      (
        DictionaryEntry,
        BaseReferences<_$AppDatabase, $DictionaryEntriesTable, DictionaryEntry>,
      ),
      DictionaryEntry,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder = AppMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppMetaTableUpdateCompanionBuilder = AppMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaRow,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaRow,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaRow>,
          ),
          AppMetaRow,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppMetaTable, AppMetaRow>(table),
                  BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaRow,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaRow, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaRow>),
      AppMetaRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LessonsTableTableManager get lessons =>
      $$LessonsTableTableManager(_db, _db.lessons);
  $$LessonPlfsTableTableManager get lessonPlfs =>
      $$LessonPlfsTableTableManager(_db, _db.lessonPlfs);
  $$LessonExercisesTableTableManager get lessonExercises =>
      $$LessonExercisesTableTableManager(_db, _db.lessonExercises);
  $$StudyCardsTableTableManager get studyCards =>
      $$StudyCardsTableTableManager(_db, _db.studyCards);
  $$FsrsStatesTableTableManager get fsrsStates =>
      $$FsrsStatesTableTableManager(_db, _db.fsrsStates);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$UserHabitStateTableTableManager get userHabitState =>
      $$UserHabitStateTableTableManager(_db, _db.userHabitState);
  $$HumorTipsTableTableManager get humorTips =>
      $$HumorTipsTableTableManager(_db, _db.humorTips);
  $$B1PlusItemsTableTableManager get b1PlusItems =>
      $$B1PlusItemsTableTableManager(_db, _db.b1PlusItems);
  $$DictionaryEntriesTableTableManager get dictionaryEntries =>
      $$DictionaryEntriesTableTableManager(_db, _db.dictionaryEntries);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
}
