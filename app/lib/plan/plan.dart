library;

import 'package:board_shapes/board_shapes.dart';

enum PlusFeature {
  allPapers,

  allCovers,

  documentTemplates,

  externalLibraries,

  customShapes,

  ai,

  cloud,

  videoExport,
}

abstract final class PlanRules {
  static const String freePaperGroup = 'basic';

  static const String freeCoverGroup = 'plain';

  static bool paperNeedsPlus(String? id) {
    final t = PaperTemplates.resolve(id);
    return t != null && t.group != freePaperGroup;
  }

  static bool coverNeedsPlus(String? id) {
    final d = CoverDesigns.resolve(id);
    return d != null && d.group != freeCoverGroup;
  }
}

enum PlusBenefitRoute { ai, cloud, papers, templates, libraries, video }

abstract interface class PlusTries {
  bool canTry(PlusBenefitRoute route);

  void tryIt(PlusBenefitRoute route);
}
