part of 'shell_controller.dart';

abstract interface class ShapePrompts {
  Future<AiShapeOutcome?> runAiShape(
    AiRequest request, {
    required StyleTheme style,
    required bool canInsert,
  });
}

extension ShapeActions on ShellController {
  Future<void> createShapeWithAi([EditorController? into]) async {
    final ai = services.ai;
    if (ai == null || !offersAi) return;
    if (!await ensurePlus(PlusFeature.customShapes)) return;
    if (!await _aiReady()) return;
    final request = _withPlanRetry(
      AiRequest(
        kind: AiKind.shape,
        run: (prompt, cancel) => ai.run(AiKind.shape, prompt, cancel: cancel),
      ),
    );
    final outcome = await shapePrompts?.runAiShape(
      request,
      style: (into?.profile ?? ProfileSpec.diagram).style,
      canInsert: into != null,
    );
    switch (outcome) {
      case null:
        return;
      case AiShapeFailed(problem: AiProblem.needsPlus):
        if (services.plan.isPlus) {
          notify(const AiPlanPendingNotice());
        } else {
          await offerPlus?.call(PlusFeature.customShapes);
        }
      case AiShapeFailed(problem: AiProblem.signedOut):
        await aiPrompts?.offerAccount();
      case AiShapeFailed(:final problem):
        notify(AiProblemNotice(problem));
      case AiShapeKept(
        :final spec,
        :final name,
        :final insert,
        :final remaining,
      ):
        final MyShape shape;
        try {
          shape = await services.packs.myShapes.add(spec, name: name);
        } on Object {
          notify(const ShapeSaveFailedNotice());
          return;
        }
        if (insert && into != null) into.run('insert.shape', shape.id);
        notify(AiDoneNotice(AiKind.shape, remaining: remaining));
    }
  }

  Future<void> uploadShapes() async {
    final dialogs = switch (services.dialogs) {
      final SvgDialogs d => d,
      _ => null,
    };
    if (dialogs == null) return;
    if (!await ensurePlus(PlusFeature.customShapes)) return;
    final files = await dialogs.openSvgs();
    if (files.isEmpty) return;
    const converter = SvgCustomShapeConverter();
    var added = 0;
    var leftOut = false;
    for (final f in files) {
      final name = paths.basenameWithoutExtension(f.name);
      final result = converter.convert(f.bytes, name: name);
      final spec = result.spec;
      if (spec == null) {
        notify(
          ShapeUploadFailedNotice(
            f.name,
            result.problem ?? SvgShapeProblem.unreadable,
          ),
        );
        continue;
      }
      try {
        await services.packs.myShapes.add(spec);
      } on Object {
        notify(const ShapeSaveFailedNotice());
        return;
      }
      added++;
      leftOut = leftOut || result.dropped;
    }
    if (added > 0) notify(ShapesAddedNotice(added, partsLeftOut: leftOut));
  }

  bool get offersShapeUpload => services.dialogs is SvgDialogs;
}
