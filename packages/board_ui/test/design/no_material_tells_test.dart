import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const Map<String, List<String>> _tells = {
  'ripples and ink splashes': [
    r'\bInkWell\b',
    r'\bInkResponse\b',
    r'\bInk\(',
    r'\bInkSplash\b',
    r'\bInkRipple\b',
    r'\bInkSparkle\b',
  ],
  'outlined text fields and floating labels': [
    r'\bOutlineInputBorder\b',
    r'\bUnderlineInputBorder\b',
    r'\blabelText\s*:',
    r'\bfloatingLabel\w*',
  ],
  'Material buttons': [
    r'\bOutlinedButton\b',
    r'\bElevatedButton\b',
    r'\bFilledButton\b',
    r'\bTextButton\b',
    r'\bIconButton\b',
    r'\bMaterialButton\b',
    r'\bRawMaterialButton\b',
    r'\bFloatingActionButton\b',
  ],
  'the hamburger, vertical dots and Material icons': [
    r'\bIcons\.',
    r'\bLucideIcons\.menu\b',
    r'\bLucideIcons\.ellipsisVertical\b',
  ],
  'Material popup menus': [
    r'\bPopupMenu\w*',
    r'\bshowMenu\b',
    r'\bMenuAnchor\b',
    r'\bMenuItemButton\b',
    r'\bSubmenuButton\b',
    r'\bDropdownButton\w*',
    r'\bDropdownMenu\w*',
  ],
  'snackbars': [
    r'\bSnackBar\w*',
    r'\bScaffoldMessenger\b',
    r'\bMaterialBanner\b',
  ],
  'Material alert dialogs': [
    r'\bAlertDialog\b',
    r'\bSimpleDialog\b',
    r'\bshowDialog\b',
    r'\bshowAdaptiveDialog\b',
    r'\bDialog\(',
    r'\bshowDatePicker\b',
    r'\bshowTimePicker\b',
  ],
  'Material chips, cards and list tiles': [
    r'\bChip\(',
    r'\bChoiceChip\b',
    r'\bFilterChip\b',
    r'\bActionChip\b',
    r'\bInputChip\b',
    r'\bRawChip\b',
    r'\bCard\(',
    r'\bListTile\b',
    r'\bCheckboxListTile\b',
    r'\bSwitchListTile\b',
    r'\bRadioListTile\b',
    r'\bExpansionTile\b',
  ],
  'Material switches, sliders and segmented buttons': [
    r'\bSwitch\(',
    r'\bSwitch\.adaptive\b',
    r'\bSlider\(',
    r'\bSlider\.adaptive\b',
    r'\bSegmentedButton\b',
    r'\bToggleButtons\b',
  ],
  'Material spinners': [
    r'\bCircularProgressIndicator\b',
    r'\bLinearProgressIndicator\b',
    r'\bRefreshIndicator\b',
  ],
  'app bars, drawers, bottom navigation': [
    r'\bAppBar\b',
    r'\bSliverAppBar\b',
    r'\bDrawer\b',
    r'\bNavigationBar\b',
    r'\bBottomNavigationBar\b',
    r'\bNavigationRail\b',
    r'\bNavigationDrawer\b',
    r'\bTabBar\b',
  ],
  'Material bottom sheets and dividers': [
    r'\bshowModalBottomSheet\b',
    r'\bshowBottomSheet\b',
    r'\bBottomSheet\(',
    r'\bVerticalDivider\b',
  ],
  'clamping scroll with a glow': [
    r'\bGlowingOverscrollIndicator\b',
    r'\bStretchingOverscrollIndicator\b',
    r'\bClampingScrollPhysics\b',
  ],
  'zoom or fade page transitions': [
    r'\bZoomPageTransitionsBuilder\b',
    r'\bFadeUpwardsPageTransitionsBuilder\b',
    r'\bFadeForwardsPageTransitionsBuilder\b',
    r'\bOpenUpwardsPageTransitionsBuilder\b',
  ],
  'hard small elevation shadows': [
    r'\belevation:\s*(?!0(\.0)?\b)[0-9.]+',
    r'\bkElevationToShadow\b',
    r'\bBoxShadow\(',
  ],
  'ALL CAPS labels': [r'\.toUpperCase\(\)'],
};

const Set<String> _notMigrated = {};

const Map<String, Set<String>> _allowed = {
  'lib/src/theme/scroll_behavior.dart': {r'\bClampingScrollPhysics\b'},
  'lib/src/commands/command_ui.dart': {r'\.toUpperCase\(\)'},
  'lib/src/theme/board_theme.dart': {r'\bBoxShadow\('},
};

final RegExp _comment = RegExp(r'''(?<![:"'])//.*$''');

List<String> _scan(File file, String path) {
  final hits = <String>[];
  final lines = file.readAsLinesSync();
  final allowed = _allowed[path] ?? const <String>{};
  for (var i = 0; i < lines.length; i++) {
    final code = lines[i].replaceAll(_comment, '');
    for (final entry in _tells.entries) {
      for (final pattern in entry.value) {
        if (allowed.contains(pattern)) continue;
        if (RegExp(pattern).hasMatch(code)) {
          hits.add('$path:${i + 1}: ${entry.key} (${lines[i].trim()})');
        }
      }
    }
  }
  return hits;
}

String? _folderOf(String path) {
  const prefix = 'lib/src/';
  if (!path.startsWith(prefix)) return null;
  final rest = path.substring(prefix.length);
  final slash = rest.indexOf('/');
  return slash < 0 ? null : rest.substring(0, slash);
}

void main() {
  final files =
      Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.contains('/generated/'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('the sources are found', () {
    expect(files, isNotEmpty);
    expect(
      files.map((f) => f.path),
      contains('lib/src/theme/board_theme.dart'),
    );
  });

  test('no Material tell outside the folders not migrated yet', () {
    final hits = <String>[];
    for (final f in files) {
      final path = f.path.replaceAll(r'\', '/');
      if (_notMigrated.contains(_folderOf(path))) continue;
      hits.addAll(_scan(f, path));
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('the design language folders are never excepted', () {
    for (final folder in const ['theme', 'widgets', 'menu']) {
      expect(_notMigrated, isNot(contains(folder)));
    }
  });

  test('a folder off the list once it is clean', () {
    for (final folder in _notMigrated) {
      final inFolder = files.where(
        (f) => _folderOf(f.path.replaceAll(r'\', '/')) == folder,
      );
      expect(inFolder, isNotEmpty, reason: '$folder no longer exists');
      final hits = [
        for (final f in inFolder) ..._scan(f, f.path.replaceAll(r'\', '/')),
      ];
      expect(
        hits,
        isNotEmpty,
        reason: '$folder has no tell left: take it off the list',
      );
    }
  });
}
