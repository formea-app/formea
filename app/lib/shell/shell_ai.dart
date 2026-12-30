part of 'shell_controller.dart';

typedef AiDraft = ({String prompt, int blocks});

final class AiRequest {
  const AiRequest({
    required this.kind,
    required this.run,
    this.prepare,
    this.actionsLeft,
  });

  final AiKind kind;

  final Future<AiDraft> Function()? prepare;

  final Future<AiOutcome> Function(String prompt, AiCancel cancel) run;

  final Future<int?> Function()? actionsLeft;
}

abstract interface class AiPrompts {
  Future<bool> offerAccount();

  Future<AiOutcome?> runAi(AiRequest request);
}

extension AiActions on ShellController {
  bool get offersAi => services.cloud != null;

  bool canCreateWithAi(DocumentSession s) =>
      offersAi && s.controller.profile.id != BoardProfile.notebook;

  bool canOrganizeWithAi(DocumentSession s) =>
      offersAi && s.controller.profile.id == BoardProfile.notebook;

  bool canCompleteWithAi(DocumentSession s) =>
      offersAi && completeTarget(s.controller) != null;

  Future<bool> _aiReady() async {
    final account = services.cloud;
    if (account == null) return false;
    final purchases = services.purchases;
    if (!services.plan.allows(PlusFeature.ai)) {
      unawaited(purchases.prepare());
      if (!await ensurePlus(PlusFeature.ai)) return false;
    }
    if (account.isSignedIn) return true;
    if (account.needsSignInAgain || !account.makesDeviceAccounts) {
      final signedIn = await aiPrompts?.offerAccount() ?? false;
      return signedIn && account.isSignedIn;
    }
    aiPreparing.value = true;
    try {
      await purchases.prepare();
    } finally {
      aiPreparing.value = false;
    }
    if (account.isSignedIn) return true;
    notify(const AiProblemNotice(AiProblem.network));
    return false;
  }

  AiRequest _withPlanRetry(AiRequest request) => AiRequest(
    kind: request.kind,
    prepare: request.prepare,
    actionsLeft: request.actionsLeft ?? services.ai?.actionsLeft,
    run: (prompt, cancel) async {
      final first = await request.run(prompt, cancel);
      if (first is! AiFailed ||
          first.problem != AiProblem.needsPlus ||
          !services.plan.isPlus ||
          cancel.isCancelled) {
        return first;
      }
      await services.purchases.refreshServer();
      if (cancel.isCancelled) return const AiCancelled();
      return request.run(prompt, cancel);
    },
  );

  Future<AiAnswer?> _runAi(AiRequest request) async {
    if (!await _aiReady()) return null;
    final outcome = await aiPrompts?.runAi(_withPlanRetry(request));
    switch (outcome) {
      case null || AiCancelled():
        return null;
      case AiAnswer():
        return outcome;
      case AiFailed(problem: AiProblem.needsPlus):
        if (services.plan.isPlus) {
          notify(const AiPlanPendingNotice());
        } else {
          await offerPlus?.call(PlusFeature.ai);
        }
      case AiFailed(problem: AiProblem.signedOut):
        await aiPrompts?.offerAccount();
      case AiFailed(:final problem):
        notify(AiProblemNotice(problem));
    }
    return null;
  }

  Future<void> createWithAi(DocumentSession s) async {
    final ai = services.ai;
    if (ai == null || !canCreateWithAi(s)) return;
    final answer = await _runAi(
      AiRequest(
        kind: AiKind.create,
        run: (prompt, cancel) => ai.run(AiKind.create, prompt, cancel: cancel),
      ),
    );
    if (answer == null || s.isClosed) return;
    final strokes = parseAiStrokes(answer.data);
    final diagram = strokes.isEmpty ? AiDiagram.tryParse(answer.data) : null;
    if (strokes.isEmpty && diagram == null) {
      notify(const AiProblemNotice(AiProblem.badAnswer));
      return;
    }
    final c = s.controller;
    final ids = strokes.isNotEmpty
        ? insertAiDrawing(c, strokes)
        : insertAiDiagram(c, diagram!).ids;
    _showInserted(c, ids);
    notify(AiDoneNotice(AiKind.create, remaining: answer.remaining));
  }

  Future<void> organizeWithAi(DocumentSession s) async {
    final ai = services.ai;
    if (ai == null || !canOrganizeWithAi(s)) return;
    var blocks = const <NoteBlock>[];
    final numbers = <int>[];
    final answer = await _runAi(
      AiRequest(
        kind: AiKind.organize,
        prepare: () async {
          final lines = await _handwriting(s);
          blocks = pageBlocks(s.controller, handwriting: lines ?? const []);
          numbers.clear();
          final prompt = organizePrompt(blocks, numbers);
          return (prompt: prompt, blocks: numbers.length);
        },
        run: (prompt, cancel) =>
            ai.run(AiKind.organize, prompt, cancel: cancel),
      ),
    );
    if (answer == null || s.isClosed) return;
    final sections = parseSections(answer.data);
    if (sections == null ||
        blocks.any((b) => b.nodes.any((id) => !s.document.contains(id)))) {
      notify(const AiProblemNotice(AiProblem.badAnswer));
      return;
    }
    if (!applyOrganize(s.controller, blocks, numbers, sections)) {
      notify(const AiProblemNotice(AiProblem.badAnswer));
      return;
    }
    notify(AiDoneNotice(AiKind.organize, remaining: answer.remaining));
  }

  Future<List<RecognizedLine>?> _handwriting(DocumentSession s) async {
    final reader = services.recognizer;
    if (!reader.isAvailable) return null;
    return readPageLines(
      s,
      services.env.renderer,
      reader,
      languages: readingLanguages(
        services.settings.value.languageCode ?? _l.localeName,
      ),
    );
  }

  Future<void> completeWithAi(DocumentSession s) async {
    final ai = services.ai;
    final target = completeTarget(s.controller);
    if (ai == null || target == null || !offersAi) return;
    final answer = await _runAi(
      AiRequest(
        kind: AiKind.complete,
        prepare: () async =>
            (prompt: completePrompt(s.controller, target), blocks: 0),
        run: (prompt, cancel) =>
            ai.run(AiKind.complete, prompt, cancel: cancel),
      ),
    );
    if (answer == null || s.isClosed) return;
    if (!applyComplete(s.controller, target.id, answer.text ?? '')) {
      notify(const AiProblemNotice(AiProblem.badAnswer));
      return;
    }
    notify(AiDoneNotice(AiKind.complete, remaining: answer.remaining));
  }
}
