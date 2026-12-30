library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart' show EraserChoice, InkMemory;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../l10n/app_languages.dart';
import 'storage_fs.dart';

const int maxRecentFiles = 10;

@immutable
final class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.languageCode,
    this.penOnlyDrawing = true,
    this.restHand = false,
    this.restHandOffered = false,
    this.defaultProfile = BoardProfile.board,
    this.recentFiles = const [],
    this.downloadPictures = true,
    this.welcomeSeen = false,
    this.backupNudgeDismissed = false,
    this.ink = const InkMemory(),
    this.eraser = const EraserChoice(),
    this.drawAndHold = true,
    this.scribbleErases = true,
    this.editablePictures = false,
    this.ratingAskedAt,
  });

  final ThemeMode themeMode;

  final String? languageCode;

  final bool penOnlyDrawing;

  final bool restHand;

  final bool restHandOffered;

  final BoardProfile defaultProfile;

  final List<String> recentFiles;

  final bool downloadPictures;

  final bool welcomeSeen;

  final bool backupNudgeDismissed;

  final InkMemory ink;

  final EraserChoice eraser;

  final bool drawAndHold;

  final bool scribbleErases;

  final bool editablePictures;

  final DateTime? ratingAskedAt;

  Locale? get locale =>
      languageCode == null ? null : localeOfLanguage(languageCode!);

  AppSettings copyWith({
    ThemeMode? themeMode,
    ({String? value})? languageCode,
    bool? penOnlyDrawing,
    bool? restHand,
    bool? restHandOffered,
    BoardProfile? defaultProfile,
    List<String>? recentFiles,
    bool? downloadPictures,
    bool? welcomeSeen,
    bool? backupNudgeDismissed,
    InkMemory? ink,
    EraserChoice? eraser,
    bool? drawAndHold,
    bool? scribbleErases,
    bool? editablePictures,
    DateTime? ratingAskedAt,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    languageCode: languageCode == null ? this.languageCode : languageCode.value,
    penOnlyDrawing: penOnlyDrawing ?? this.penOnlyDrawing,
    restHand: restHand ?? this.restHand,
    restHandOffered: restHandOffered ?? this.restHandOffered,
    defaultProfile: defaultProfile ?? this.defaultProfile,
    recentFiles: recentFiles ?? this.recentFiles,
    downloadPictures: downloadPictures ?? this.downloadPictures,
    welcomeSeen: welcomeSeen ?? this.welcomeSeen,
    backupNudgeDismissed: backupNudgeDismissed ?? this.backupNudgeDismissed,
    ink: ink ?? this.ink,
    eraser: eraser ?? this.eraser,
    drawAndHold: drawAndHold ?? this.drawAndHold,
    scribbleErases: scribbleErases ?? this.scribbleErases,
    editablePictures: editablePictures ?? this.editablePictures,
    ratingAskedAt: ratingAskedAt ?? this.ratingAskedAt,
  );

  AppSettings withRecentFile(String path) => copyWith(
    recentFiles: [
      path,
      for (final f in recentFiles)
        if (f != path) f,
    ].take(maxRecentFiles).toList(),
  );

  Map<String, Object?> toJson() => {
    'theme': themeMode.name,
    'language': ?languageCode,
    'penOnlyDrawing': penOnlyDrawing,
    'restHand': restHand,
    'restHandOffered': restHandOffered,
    'defaultProfile': defaultProfile.id,
    'recentFiles': recentFiles,
    'downloadPictures': downloadPictures,
    'welcomeSeen': welcomeSeen,
    'backupNudgeDismissed': backupNudgeDismissed,
    'ink': ink.toJson(),
    'eraser': eraser.toJson(),
    'drawAndHold': drawAndHold,
    'scribbleErases': scribbleErases,
    'editablePictures': editablePictures,
    'ratingAskedAt': ?ratingAskedAt?.millisecondsSinceEpoch,
  };

  static AppSettings fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const AppSettings();
    final theme = json['theme'];
    final lang = json['language'];
    final recent = json['recentFiles'];
    final rated = json['ratingAskedAt'];
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => ThemeMode.system,
      ),
      languageCode: lang is String && languagesFor(web: kIsWeb).contains(lang)
          ? lang
          : null,
      penOnlyDrawing: json['penOnlyDrawing'] != false,
      restHand: json['restHand'] == true,
      restHandOffered: json['restHandOffered'] == true,
      defaultProfile: BoardProfile.fromId(json['defaultProfile']),
      recentFiles: [
        if (recent is List<Object?>)
          for (final f in recent)
            if (f is String) f,
      ].take(maxRecentFiles).toList(),
      downloadPictures: json['downloadPictures'] != false,
      welcomeSeen: json['welcomeSeen'] == true,
      backupNudgeDismissed: json['backupNudgeDismissed'] == true,
      ink: InkMemory.fromJson(json['ink']),
      eraser: EraserChoice.fromJson(json['eraser']),
      drawAndHold: json['drawAndHold'] != false,
      scribbleErases: json['scribbleErases'] != false,
      editablePictures: json['editablePictures'] == true,
      ratingAskedAt: rated is int
          ? DateTime.fromMillisecondsSinceEpoch(rated)
          : null,
    );
  }
}

final class SettingsStore extends ChangeNotifier {
  SettingsStore._(this.fs, this.path, this._value);

  static Future<SettingsStore> open(StorageFs fs, String path) async {
    var value = const AppSettings();
    final bytes = await fs.read(path);
    if (bytes != null) {
      try {
        value = AppSettings.fromJson(jsonDecode(utf8.decode(bytes)));
      } on FormatException {
        value = const AppSettings();
      }
    }
    return SettingsStore._(fs, path, value);
  }

  final StorageFs fs;

  final String path;

  AppSettings _value;

  AppSettings get value => _value;

  Future<void>? _writing;

  bool _stale = false;

  Future<void> update(AppSettings Function(AppSettings s) change) {
    _value = change(_value);
    notifyListeners();
    _stale = true;
    return _writing ??= _writeNewest();
  }

  Future<void> _writeNewest() async {
    while (_stale) {
      _stale = false;
      await _write();
    }
    _writing = null;
  }

  Future<void> _write() async {
    try {
      await fs.writeAtomic(
        path,
        Uint8List.fromList(
          utf8.encode(
            const JsonEncoder.withIndent('  ').convert(_value.toJson()),
          ),
        ),
      );
    } on Object {}
  }
}
