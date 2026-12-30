library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../app/app_services.dart';
import '../cloud/cloud_config.dart';
import '../cloud/invite_arrival.dart';
import '../cloud/share_sheet.dart';
import '../sync/cloud_sync.dart';
import 'web_arrival.dart' show until;

String? inviteTokenOf(Uri link, CloudConfig config) {
  if (!link.isScheme('https') || link.host != config.site.host) return null;
  if (link.path != invitePath && link.path != '$invitePath/') return null;
  return CloudSharing.tokenIn(link.fragment);
}

StreamSubscription<Uri>? listenToInvites({
  required AppServices services,
  required Future<void> Function(String document) open,
  required BuildContext? Function() ui,
}) {
  final links = services.appLinks;
  final sync = services.sync;
  final account = services.cloud;
  if (links == null || sync == null || account == null) return null;
  final waiting = <String>{};
  Future<void> turn = Future.value();

  Future<void> answer(String token) async {
    try {
      await until(account, () => account.isRestored);
      await until(
        services.settings,
        () => !services.welcome.shouldShow(services.settings.value),
      );
      final context = ui();
      if (context == null || !context.mounted) return;
      final document = await showJoinSheet(
        context,
        sync,
        link: sync.inviteLink(token).toString(),
      );
      if (document != null) await open(document);
    } finally {
      waiting.remove(token);
    }
  }

  return links.listen((link) {
    final token = inviteTokenOf(link, account.config);
    if (token == null || !waiting.add(token)) return;
    turn = turn.then((_) => answer(token));
  }, onError: (Object _) {});
}
