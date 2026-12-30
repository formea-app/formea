library;

import 'package:board_core/board_core.dart';

import 'ink_memory.dart';

final class StyleTheme {
  const StyleTheme({
    required this.roles,
    this.stickyPalette = defaultStickyPalette,
    this.shapePalette = defaultShapePalette,
    this.penPalette = defaultPenPalette,
    this.highlighterPalette = defaultHighlighterPalette,
    this.textFontSize = TextStyleSpec.shapeFontSize,
  });

  final Map<StyleRole, Map<String, Object?>> roles;

  final List<ColorValue> stickyPalette;

  final List<ColorValue> shapePalette;

  final List<ColorValue> penPalette;

  final List<ColorValue> highlighterPalette;

  List<ColorValue> inkPalette(InkBrush brush) =>
      brush == InkBrush.highlighter ? highlighterPalette : penPalette;

  final double textFontSize;

  static const List<ColorValue> defaultStickyPalette = [
    ColorValue(0xFFFFE066),
    ColorValue(0xFFFFB86B),
    ColorValue(0xFFFF9EC4),
    ColorValue(0xFFC9A7FF),
    ColorValue(0xFF8FC7FF),
    ColorValue(0xFF9BE39B),
    ColorValue(0xFFE3E3E0),
  ];

  static const List<ColorValue> defaultShapePalette = [
    ColorValue(0xFF1F2328),
    ColorValue(0xFF60646C),
    ColorValue(0xFF2F6FED),
    ColorValue(0xFF12A594),
    ColorValue(0xFF46A758),
    ColorValue(0xFFF5A524),
    ColorValue(0xFFE5484D),
    ColorValue(0xFFD6409F),
    ColorValue(0xFF8E4EC6),
    ColorValue(0xFFFFFFFF),
  ];

  static const List<ColorValue> defaultPenPalette = [
    ColorValue(0xFF1F2328),
    ColorValue(0xFF2F6FED),
    ColorValue(0xFFE5484D),
    ColorValue(0xFF46A758),
    ColorValue(0xFFF5A524),
    ColorValue(0xFF8E4EC6),
    ColorValue(0xFFD6409F),
    ColorValue(0xFF12A594),
    ColorValue(0xFF60646C),
    ColorValue(0xFFFFFFFF),
  ];

  static const List<ColorValue> defaultHighlighterPalette = [
    InkMemory.highlighterColor,
    ColorValue(0xFF46A758),
    ColorValue(0xFFD6409F),
    ColorValue(0xFF2F6FED),
    ColorValue(0xFFF5A524),
    ColorValue(0xFF8E4EC6),
    ColorValue(0xFFE5484D),
    ColorValue(0xFF12A594),
    ColorValue(0xFF60646C),
  ];

  List<ColorValue> get shapeTints => [for (final c in shapePalette) tint(c)];

  static ColorValue tint(ColorValue color, [double amount = 0.18]) {
    int mix(int channel) => (255 + (channel - 255) * amount).round();
    return ColorValue.rgb(mix(color.red), mix(color.green), mix(color.blue));
  }

  Map<String, Object?> propsFor(StyleRole role) => roles[role] ?? const {};
}

const String _ink = '#1F2328';
const String _grey = '#60646C';

const Map<StyleRole, Map<String, Object?>> _common = {
  StyleRole.note: {K.fill: '#FFE066', K.stroke: 'none', K.tColor: _ink},
  StyleRole.text: {K.fill: 'none', K.stroke: 'none', K.tColor: _ink},
  StyleRole.icon: {
    K.fill: '#FFFFFF',
    K.stroke: _ink,
    K.strokeW: 1.5,
    K.tColor: _ink,
  },
  StyleRole.container: {
    K.fill: 'none',
    K.stroke: _grey,
    K.strokeW: 1.5,
    K.tColor: _ink,
  },
  StyleRole.solid: {K.fill: _ink, K.stroke: 'none', K.tColor: _ink},
  StyleRole.artwork: {K.fill: 'none', K.stroke: 'none', K.tColor: _ink},
};

final class ProfileSpec {
  const ProfileSpec({
    required this.id,
    required this.defaultTool,
    required this.toolbar,
    required this.libraries,
    required this.style,
    required this.pageDefaults,
    required this.connectorDefaults,
    required this.inkDefaults,
    required this.preferPorts,
    required this.showLibraryPanel,
    required this.showInspector,
    required this.showPages,
    required this.textOnDoubleClick,
  });

  final BoardProfile id;

  final String defaultTool;

  final List<String> toolbar;

  final List<String> libraries;

  final StyleTheme style;

  final Map<String, Object?> pageDefaults;

  final Map<String, Object?> connectorDefaults;

  final Map<String, Object?> inkDefaults;

  final bool preferPorts;

  final bool showLibraryPanel;

  final bool showInspector;

  final bool showPages;

  final bool textOnDoubleClick;

  static const ProfileSpec board = ProfileSpec(
    id: BoardProfile.board,
    defaultTool: 'select',
    toolbar: [
      'tool.select',
      'tool.text',
      'insert.shape',
      'insert.sticky',
      'insert.image',
      'tool.connector',
      'tool.pen',
      'tool.eraser',
    ],
    libraries: ['basic', 'note'],
    style: StyleTheme(
      textFontSize: 18,
      roles: {
        ..._common,
        StyleRole.surface: {
          K.fill: '#2F6FED',
          K.stroke: 'none',
          K.tColor: '#FFFFFF',
        },
        StyleRole.outline: {K.fill: 'none', K.stroke: _ink, K.strokeW: 2},
      },
    ),
    pageDefaults: {K.grid: 'dots', K.gridSize: 20, K.snap: false},
    connectorDefaults: {
      K.route: 'straight',
      K.startMarker: 'none',
      K.endMarker: 'arrow',
      K.stroke: _ink,
      K.strokeW: 2,
    },
    inkDefaults: {K.brush: 'pen', K.color: _ink, K.size: 3},
    preferPorts: false,
    showLibraryPanel: false,
    showInspector: false,
    showPages: false,
    textOnDoubleClick: true,
  );

  static const ProfileSpec diagram = ProfileSpec(
    id: BoardProfile.diagram,
    defaultTool: 'select',
    toolbar: [
      'tool.select',
      'insert.shape',
      'tool.connector',
      'tool.text',
      'tool.hand',
    ],
    libraries: ['flow', 'uml', 'net', 'er', 'c4', 'basic'],
    style: StyleTheme(
      roles: {
        ..._common,
        StyleRole.surface: {
          K.fill: '#FFFFFF',
          K.stroke: _ink,
          K.strokeW: 1.5,
          K.tColor: _ink,
        },
        StyleRole.outline: {K.fill: 'none', K.stroke: _ink, K.strokeW: 1.5},
      },
    ),
    pageDefaults: {K.grid: 'lines', K.gridSize: 10, K.snap: true},
    connectorDefaults: {
      K.route: 'elbow',
      K.startMarker: 'none',
      K.endMarker: 'arrow',
      K.stroke: _ink,
      K.strokeW: 1.5,
      K.corner: 4,
    },
    inkDefaults: {K.brush: 'pen', K.color: _ink, K.size: 2},
    preferPorts: true,
    showLibraryPanel: true,
    showInspector: true,
    showPages: true,
    textOnDoubleClick: false,
  );

  static const ProfileSpec sketch = ProfileSpec(
    id: BoardProfile.sketch,
    defaultTool: 'pen',
    toolbar: [
      'tool.pen',
      'tool.eraser',
      'tool.lasso',
      'tool.select',
      'insert.shape',
      'tool.text',
    ],
    libraries: ['basic'],
    style: StyleTheme(
      textFontSize: 18,
      roles: {
        ..._common,
        StyleRole.surface: {
          K.fill: 'none',
          K.stroke: _ink,
          K.strokeW: 2,
          K.tColor: _ink,
        },
        StyleRole.outline: {K.fill: 'none', K.stroke: _ink, K.strokeW: 2},
      },
    ),
    pageDefaults: {K.grid: 'none', K.gridSize: 20, K.snap: false},
    connectorDefaults: {
      K.route: 'curve',
      K.startMarker: 'none',
      K.endMarker: 'arrow',
      K.stroke: _ink,
      K.strokeW: 2,
    },
    inkDefaults: {K.brush: 'pen', K.color: _ink, K.size: 3},
    preferPorts: false,
    showLibraryPanel: false,
    showInspector: false,
    showPages: false,
    textOnDoubleClick: true,
  );

  static const ProfileSpec notebook = ProfileSpec(
    id: BoardProfile.notebook,
    defaultTool: 'pen',
    toolbar: [
      'tool.pen',
      'tool.eraser',
      'tool.lasso',
      'tool.select',
      'tool.text',
      'insert.shape',
      'insert.image',
      'insert.sticky',
    ],
    libraries: ['basic', 'elec', 'logic', 'note', 'pid', 'plan'],
    style: StyleTheme(
      textFontSize: 14,
      roles: {
        ..._common,
        StyleRole.surface: {
          K.fill: 'none',
          K.stroke: _ink,
          K.strokeW: 1.5,
          K.tColor: _ink,
        },
        StyleRole.outline: {K.fill: 'none', K.stroke: _ink, K.strokeW: 1.5},
      },
    ),
    pageDefaults: {
      K.grid: 'none',
      K.gridSize: 20,
      K.snap: false,
      K.paperW: 595.28,
      K.paperH: 841.89,
      K.paper: 'ruled.wide',
    },
    connectorDefaults: {
      K.route: 'straight',
      K.startMarker: 'none',
      K.endMarker: 'arrow',
      K.stroke: _ink,
      K.strokeW: 1.5,
    },
    inkDefaults: {K.brush: 'pen', K.color: _ink, K.size: 1.6},
    preferPorts: false,
    showLibraryPanel: false,
    showInspector: false,
    showPages: true,
    textOnDoubleClick: false,
  );

  static ProfileSpec of(BoardProfile p) => switch (p) {
    BoardProfile.board => board,
    BoardProfile.diagram => diagram,
    BoardProfile.sketch => sketch,
    BoardProfile.notebook => notebook,
  };
}
