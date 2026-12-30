library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/app_services.dart';
import '../brand.dart';
import '../cloud/account_sheet.dart';
import '../cloud/invite_arrival.dart';
import '../cloud/share_sheet.dart';
import '../cloud/sign_in_sheet.dart';
import '../cloud/social_sign_in.dart';
import '../cloud/web_social_sign_in.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/payment_return.dart';
import '../plan/plus_sheet.dart';
import '../platform/page_session.dart';
import '../sync/cloud_sync.dart';

Future<void> runWebArrival({
  required AppServices services,
  required PageSession page,
  required Future<void> Function(String document) open,
  required BuildContext? Function() ui,
}) async {
  final account = services.cloud;
  if (account == null) return;
  final signIn = WebSocialSignIn(account: account, page: page).complete();
  final hadInvite = pendingInvite(page) != null;
  final paid = takeCheckoutPaid(page);
  await until(account, () => account.isRestored);
  final end = await signIn;
  await until(
    services.settings,
    () => !services.welcome.shouldShow(services.settings.value),
  );
  var context = ui();
  if (context == null || !context.mounted) return;
  if (end != null) {
    final l = AppL10n.of(context);
    switch (end.outcome) {
      case SocialSignedIn():
        unawaited(
          showBoardNotice(
            context,
            message: l.accountSignedInNotice,
            icon: LucideIcons.circleCheck,
          ),
        );
      case SocialCancelled():
        break;
      case SocialFailed(:final problem):
        unawaited(
          showBoardNotice(
            context,
            message: describeSocialProblem(l, end.provider, problem),
          ),
        );
    }
  }
  final buying = takeBuying(page);
  if (buying && end?.outcome is SocialSignedIn) {
    await services.plan.refresh();
    context = ui();
    if (context == null || !context.mounted) return;
    if (!services.plan.isPlus) {
      unawaited(showPlusSheet(context, services.plan));
    }
  }
  if (paid && account.isSignedIn) {
    unawaited(_welcomePlan(services, ui));
  }
  final sync = services.sync;
  if (!hadInvite || sync == null) return;
  if (!account.isSignedIn) {
    await showAccountSheet(context, account, create: true);
    context = ui();
    if (context == null || !context.mounted) return;
  }
  final token = pendingInvite(page);
  clearInvite(page);
  if (token == null || !account.isSignedIn) return;
  final document = await showJoinSheet(
    context,
    sync,
    link: sync.inviteLink(token).toString(),
  );
  if (document != null) await open(document);
}

Future<void> _welcomePlan(
  AppServices services,
  BuildContext? Function() ui,
) async {
  if (!await awaitPaidPlan(services.plan)) return;
  final context = ui();
  if (context == null || !context.mounted) return;
  unawaited(
    showBoardNotice(
      context,
      message: AppL10n.of(context).plusActiveTitle(AppBrand.plusName),
      icon: LucideIcons.circleCheck,
    ),
  );
}

Future<void> until(Listenable source, bool Function() ready) {
  if (ready()) return Future.value();
  final done = Completer<void>();
  void look() {
    if (!ready()) return;
    source.removeListener(look);
    done.complete();
  }

  source.addListener(look);
  return done.future;
}
