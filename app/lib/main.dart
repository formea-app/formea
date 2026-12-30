library;

import 'package:board_view/board_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app_services.dart';
import 'app/boards_app.dart';
import 'app/other_tab_app.dart';
import 'cloud/invite_arrival.dart';
import 'cloud/web_social_sign_in.dart';
import 'packs/pack_licenses.dart';
import 'plan/payment_return.dart';
import 'platform/page_session.dart';
import 'platform/tab_guard.dart';
import 'platform/touch_samples_channel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  BoardFonts.registerLicenses();
  registerPackLicenses();
  if (!kIsWeb) await BoardFonts.load();
  listenToTouchSamples();
  final page = platformPageSession();
  final back =
      page != null && (noteCheckoutReturn(page) || noteSignInReturn(page));
  if (page != null) pendingInvite(page);
  final tabs = platformTabGuard();
  if (tabs != null && !await tabs.claim()) {
    runApp(OtherTabApp(guard: tabs, takeOver: back));
    await tabs.granted;
  }
  final services = await AppServices.platform(welcome: true);
  runApp(BoardsApp(services: services));
}
