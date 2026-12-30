library;

import '../storage/settings_store.dart';

const bool kWelcomeOffersPlus = true;

final class WelcomeGate {
  WelcomeGate({this.enabled = false});

  final bool enabled;

  bool shownThisRun = false;

  bool shouldShow(AppSettings settings) => enabled && !settings.welcomeSeen;
}
