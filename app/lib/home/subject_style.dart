library;

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import '../storage/library_store.dart';

IconData subjectIconData(String id) => switch (SubjectIcons.resolve(id)) {
  SubjectIcons.calculator => LucideIcons.calculator,
  SubjectIcons.flask => LucideIcons.flaskConical,
  SubjectIcons.atom => LucideIcons.atom,
  SubjectIcons.leaf => LucideIcons.leaf,
  SubjectIcons.globe => LucideIcons.globe,
  SubjectIcons.landmark => LucideIcons.landmark,
  SubjectIcons.languages => LucideIcons.languages,
  SubjectIcons.palette => LucideIcons.palette,
  SubjectIcons.music => LucideIcons.music,
  SubjectIcons.code => LucideIcons.code,
  SubjectIcons.dumbbell => LucideIcons.dumbbell,
  _ => LucideIcons.book,
};

String subjectIconName(AppL10n l, String id) =>
    switch (SubjectIcons.resolve(id)) {
      SubjectIcons.calculator => l.subjectIconCalculator,
      SubjectIcons.flask => l.subjectIconFlask,
      SubjectIcons.atom => l.subjectIconAtom,
      SubjectIcons.leaf => l.subjectIconLeaf,
      SubjectIcons.globe => l.subjectIconGlobe,
      SubjectIcons.landmark => l.subjectIconLandmark,
      SubjectIcons.languages => l.subjectIconLanguages,
      SubjectIcons.palette => l.subjectIconPalette,
      SubjectIcons.music => l.subjectIconMusic,
      SubjectIcons.code => l.subjectIconCode,
      SubjectIcons.dumbbell => l.subjectIconDumbbell,
      _ => l.subjectIconBook,
    };

Color subjectColor(ColorValue c) => Color(c.argb);

class SubjectBadge extends StatelessWidget {
  const SubjectBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 24,
  });

  SubjectBadge.of(LibrarySubject subject, {Key? key, double size = 24})
    : this(key: key, icon: subject.icon, color: subject.color, size: size);

  final String icon;

  final ColorValue color;

  final double size;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final c = subjectColor(color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: blendsWithChrome(c, t)
            ? Border.all(color: swatchOutline(c, t))
            : null,
      ),
      child: Icon(
        subjectIconData(icon),
        size: size * 0.56,
        color: const Color(0xFFFFFFFF),
      ),
    );
  }
}
