part of 'library_store.dart';

extension LibrarySubjects on LibraryStore {
  List<LibrarySubject> get subjects => List.unmodifiable(_subjects);

  LibrarySubject? subject(String? id) {
    if (id == null) return null;
    for (final s in _subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  LibrarySubject? subjectOf(LibraryEntry entry) => subject(entry.subject);

  List<LibraryEntry> documentsIn(String? id) => id == null
      ? documents
      : [
          for (final e in documents)
            if (e.subject == id) e,
        ];

  ColorValue nextSubjectColor() {
    final used = {for (final s in _subjects) s.color};
    for (final c in CoverDesigns.palette) {
      if (!used.contains(c)) return c;
    }
    return CoverDesigns.palette[_subjects.length % CoverDesigns.palette.length];
  }

  Future<LibrarySubject> createSubject(
    String name, {
    ColorValue? color,
    String icon = SubjectIcons.book,
  }) => _serial(() async {
    final s = LibrarySubject(
      id: _newSubjectId(),
      name: _checkName(name),
      color: color ?? nextSubjectColor(),
      icon: icon,
    );
    _subjects.add(s);
    await _writeIndex();
    return s;
  });

  Future<void> renameSubject(String id, String name) {
    final trimmed = _checkName(name);
    return _changeSubject(id, (s) => s.copyWith(name: trimmed));
  }

  Future<void> recolorSubject(String id, ColorValue color) =>
      _changeSubject(id, (s) => s.copyWith(color: color));

  Future<void> setSubjectIcon(String id, String icon) =>
      _changeSubject(id, (s) => s.copyWith(icon: icon));

  Future<void> updateSubject(
    String id, {
    String? name,
    ColorValue? color,
    String? icon,
  }) {
    final trimmed = name == null ? null : _checkName(name);
    return _changeSubject(
      id,
      (s) => s.copyWith(name: trimmed, color: color, icon: icon),
    );
  }

  Future<void> deleteSubject(String id) => _serial(() async {
    final i = _subjects.indexWhere((s) => s.id == id);
    if (i < 0) throw StateError('no subject $id');
    _subjects.removeAt(i);
    for (final e in [..._entries.values]) {
      if (e.subject == id) {
        _entries[e.id] = e.copyWith(subject: (value: null));
      }
    }
    await _writeIndex();
  });

  Future<void> setEntrySubject(String entryId, String? subjectId) =>
      _serial(() async {
        final e = _require(entryId);
        _entries[entryId] = e.copyWith(
          subject: (value: _knownSubject(subjectId)),
        );
        await _writeIndex();
      });

  Future<void> _changeSubject(
    String id,
    LibrarySubject Function(LibrarySubject s) change,
  ) => _serial(() async {
    final i = _subjects.indexWhere((s) => s.id == id);
    if (i < 0) throw StateError('no subject $id');
    _subjects[i] = change(_subjects[i]);
    await _writeIndex();
  });

  String? _knownSubject(String? id) => subject(id)?.id;

  String _newSubjectId() {
    var id = _ids.next().value;
    while (subject(id) != null) {
      id = _ids.next().value;
    }
    return id;
  }

  static String _checkName(String name) {
    final t = name.trim();
    if (t.isEmpty) throw ArgumentError.value(name, 'name', 'empty');
    return t;
  }

  void _readSubjects(Object? raw) {
    _subjects.clear();
    if (raw is! List<Object?>) return;
    for (final item in raw) {
      final s = LibrarySubject.fromJson(item);
      if (s != null && subject(s.id) == null) _subjects.add(s);
    }
  }
}
