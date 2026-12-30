part of 'shell_controller.dart';

abstract interface class LibraryPrompts {
  Future<void> showLibraries();
}

extension PlusTryRoutes on ShellController {
  bool canTryPlus(PlusBenefitRoute route) => switch (route) {
    PlusBenefitRoute.ai => offersAi && services.ai != null,
    PlusBenefitRoute.cloud => services.sync != null,
    PlusBenefitRoute.video => offersVideo && active != null,
    PlusBenefitRoute.libraries => prompts is LibraryPrompts,
    PlusBenefitRoute.papers || PlusBenefitRoute.templates => true,
  };

  Future<void> tryPlus(PlusBenefitRoute route) async {
    if (!canTryPlus(route)) return;
    switch (route) {
      case PlusBenefitRoute.ai:
        await createWithAi(newDocument(profile: BoardProfile.diagram));
      case PlusBenefitRoute.cloud:
        await prompts?.showSettings();
      case PlusBenefitRoute.papers:
        await newNotebook();
      case PlusBenefitRoute.templates:
        activate(null);
      case PlusBenefitRoute.libraries:
        await (prompts as LibraryPrompts?)?.showLibraries();
      case PlusBenefitRoute.video:
        await exportVideo(active!);
    }
  }
}
