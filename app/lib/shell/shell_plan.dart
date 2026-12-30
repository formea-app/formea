part of 'shell_controller.dart';

extension PlanGates on ShellController {
  Future<bool> ensurePlus(PlusFeature feature) async {
    if (services.plan.allows(feature)) return true;
    return await offerPlus?.call(feature) ?? false;
  }

  Future<DocumentSession?> createDocument({
    BoardProfile? profile,
    DocumentTemplate? template,
  }) {
    DocumentSession make() => newDocument(profile: profile, template: template);
    if (template == null || !services.plan.templatesLocked) {
      return Future.value(make());
    }
    return ensurePlus(
      PlusFeature.documentTemplates,
    ).then((ok) => ok ? make() : null);
  }
}
