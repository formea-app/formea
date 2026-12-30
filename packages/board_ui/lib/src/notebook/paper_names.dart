library;

import '../l10n/generated/board_l10n.dart';

String paperTemplateName(BoardL10n l, String id) => switch (id) {
  'blank' => l.paper_blank,
  'dots' => l.paper_dots,
  'grid.small' => l.paper_grid_small,
  'grid.large' => l.paper_grid_large,
  'ruled.narrow' => l.paper_ruled_narrow,
  'ruled.wide' => l.paper_ruled_wide,
  'cornell' => l.paper_cornell,
  'legal' => l.paper_legal,
  'column.one' => l.paper_column_one,
  'column.two' => l.paper_column_two,
  'todo' => l.paper_todo,
  'day' => l.paper_day,
  'week' => l.paper_week,
  'month' => l.paper_month,
  'engineering' => l.paper_engineering,
  'isometric' => l.paper_isometric,
  'hex' => l.paper_hex,
  'music.staff' => l.paper_music_staff,
  'music.tab' => l.paper_music_tab,
  'music.staffTab' => l.paper_music_staffTab,
  _ => id,
};

String paperGroupName(BoardL10n l, String id) => switch (id) {
  'basic' => l.paperGroup_basic,
  'writing' => l.paperGroup_writing,
  'planner' => l.paperGroup_planner,
  'technical' => l.paperGroup_technical,
  'music' => l.paperGroup_music,
  _ => id,
};

String paperColorName(BoardL10n l, String id) => switch (id) {
  'white' => l.paperColor_white,
  'cream' => l.paperColor_cream,
  'yellow' => l.paperColor_yellow,
  'dark' => l.paperColor_dark,
  _ => id,
};

String paperSizeName(BoardL10n l, String id) => switch (id) {
  'a4' => l.paperSize_a4,
  'letter' => l.paperSize_letter,
  'a5' => l.paperSize_a5,
  'pocket' => l.paperSize_pocket,
  _ => id,
};

String coverName(BoardL10n l, String id) => switch (id) {
  'plain' => l.cover_plain,
  'linen' => l.cover_linen,
  'ribbon' => l.cover_ribbon,
  'marble' => l.cover_marble,
  'bands' => l.cover_bands,
  'circles' => l.cover_circles,
  'sunrise' => l.cover_sunrise,
  'mountains' => l.cover_mountains,
  'tiles' => l.cover_tiles,
  'terrazzo' => l.cover_terrazzo,
  'waves' => l.cover_waves,
  'constellation' => l.cover_constellation,
  'halftone' => l.cover_halftone,
  'chevron' => l.cover_chevron,
  _ => id,
};

String coverGroupName(BoardL10n l, String id) => switch (id) {
  'plain' => l.coverGroup_plain,
  'geometric' => l.coverGroup_geometric,
  'pattern' => l.coverGroup_pattern,
  _ => id,
};
