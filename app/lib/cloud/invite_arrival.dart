library;

import '../platform/page_session.dart';
import '../sync/cloud_sync.dart';

const String _inviteKey = 'formea.join';

const String invitePath = '/join';

String? pendingInvite(PageSession page) {
  final at = page.location;
  final onJoin = at.path == invitePath || at.path == '$invitePath/';
  if (onJoin) {
    final token = CloudSharing.tokenIn(at.fragment);
    if (token != null) page.write(_inviteKey, token);
    page.replaceAddress(Uri(path: '/'));
  }
  final kept = page.read(_inviteKey);
  return kept == null ? null : CloudSharing.tokenIn(kept);
}

void clearInvite(PageSession page) => page.write(_inviteKey, null);
